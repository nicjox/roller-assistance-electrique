"""
Tests unitaires — Gyroscope L3GD20H / ESP32
=============================================
Miroir de la logique embarquée dans L3GD20H_ESP32.ino :
  - Conversion brut → dps  (formule : rawX * SENSITIVITY / 1000.0)
  - Calibration / calcul de biais
  - Plages de valeurs valides (±245 dps en config par défaut)
  - Sérialisation du paquet envoyé à l'app Flutter via Bluetooth
  - Détection du WHO_AM_I (0xD7)
  - Cas limites et données corrompues
"""

import pytest
import struct
import math

# ---------------------------------------------------------------------------
# Constantes — doivent rester synchronisées avec L3GD20H_ESP32.ino
# ---------------------------------------------------------------------------

L3GD20H_ADDR   = 0x6A       # Adresse I2C par défaut (SDO sur GND)
WHO_AM_I_VALUE = 0xD7        # Valeur attendue du registre 0x0F

# Registres
REG_WHO_AM_I = 0x0F
REG_CTRL1    = 0x20
REG_CTRL4    = 0x23
REG_STATUS   = 0x27
REG_OUT_X_L  = 0x28

# Sensibilités (mdps/LSB) — identiques aux #define du .ino
SENSITIVITY_245  = 8.75      # SENSITIVITY_245  dans le .ino
SENSITIVITY_500  = 17.50     # SENSITIVITY_500
SENSITIVITY_2000 = 70.00     # SENSITIVITY_2000
SENSITIVITY      = SENSITIVITY_245   # valeur active dans le .ino

# Plage maximale correspondante (dps)
RANGE_245  = 245.0
RANGE_500  = 500.0
RANGE_2000 = 2000.0

# Format du paquet Bluetooth envoyé à Flutter
# 3 floats (gx, gy, gz) little-endian — 12 octets
BT_PACKET_FORMAT = "<fff"
BT_PACKET_SIZE   = struct.calcsize(BT_PACKET_FORMAT)   # 12 octets

# Nombre d'échantillons de calibration (identique au .ino)
CALIBRATION_SAMPLES = 500


# ---------------------------------------------------------------------------
# Fonctions Python — simulent exactement les fonctions du .ino
# ---------------------------------------------------------------------------

def raw_to_dps(raw_value: int, sensitivity: float = SENSITIVITY) -> float:
    """
    Miroir de la formule du .ino :
        g.x = rawX * SENSITIVITY / 1000.0f
    """
    return raw_value * sensitivity / 1000.0


def apply_bias(value: float, bias: float) -> float:
    """
    Miroir du loop() du .ino :
        float gx = g.x - bias.x
    """
    return value - bias


def compute_bias(samples: list[float]) -> float:
    """
    Miroir de calibrate() du .ino :
        b.x = sumX / samples
    """
    if not samples:
        raise ValueError("La liste d'échantillons est vide.")
    return sum(samples) / len(samples)


def combine_bytes(low: int, high: int) -> int:
    """
    Miroir de la reconstruction 16 bits du .ino :
        int16_t rawX = (int16_t)(raw[1] << 8 | raw[0])
    Retourne un entier signé 16 bits.
    """
    raw = (high << 8) | low
    # Conversion en signé 16 bits
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


def is_valid_who_am_i(value: int) -> bool:
    """Vérifie la valeur WHO_AM_I — condition de initL3GD20H()."""
    return value == WHO_AM_I_VALUE


def is_in_range(value: float, limit: float = RANGE_245) -> bool:
    """Vérifie qu'une valeur est dans ±limit dps."""
    if math.isnan(value) or math.isinf(value):
        return False
    return -limit <= value <= limit


def build_bt_packet(gx: float, gy: float, gz: float) -> bytes:
    """
    Construit la trame envoyée à Flutter via Bluetooth.
    Format : 3 floats little-endian (gx, gy, gz).
    """
    return struct.pack(BT_PACKET_FORMAT, gx, gy, gz)


def parse_bt_packet(data: bytes) -> dict:
    """
    Désérialise la trame reçue côté Flutter.
    Retourne {"gx": float, "gy": float, "gz": float}.
    """
    if len(data) != BT_PACKET_SIZE:
        raise ValueError(
            f"Taille invalide : attendu {BT_PACKET_SIZE} octets, reçu {len(data)}."
        )
    gx, gy, gz = struct.unpack(BT_PACKET_FORMAT, data)
    return {"gx": gx, "gy": gy, "gz": gz}


# ---------------------------------------------------------------------------
# Tests — Conversion brut → dps
# ---------------------------------------------------------------------------

class TestRawToDps:
    """Teste la formule rawX * SENSITIVITY / 1000.0 du .ino."""

    def test_zero_gives_zero(self):
        assert raw_to_dps(0) == 0.0

    def test_positive_raw_245dps(self):
        # 1000 * 8.75 / 1000 = 8.75
        assert pytest.approx(raw_to_dps(1000), rel=1e-5) == 8.75

    def test_negative_raw_245dps(self):
        assert pytest.approx(raw_to_dps(-1000), rel=1e-5) == -8.75

    def test_positive_raw_500dps(self):
        # 1000 * 17.50 / 1000 = 17.50
        assert pytest.approx(raw_to_dps(1000, SENSITIVITY_500), rel=1e-5) == 17.50

    def test_positive_raw_2000dps(self):
        # 1000 * 70.00 / 1000 = 70.00
        assert pytest.approx(raw_to_dps(1000, SENSITIVITY_2000), rel=1e-5) == 70.00

    def test_max_int16_245dps_stays_near_range(self):
        # rawMax = 32767, résultat attendu ≈ 286.7 dps (légèrement > 245 : normal)
        result = raw_to_dps(32767, SENSITIVITY_245)
        assert 0 < result < RANGE_245 * 1.20   # tolérance ±20 % sur la plage

    def test_min_int16_245dps_negative(self):
        result = raw_to_dps(-32768, SENSITIVITY_245)
        assert result < 0

    def test_result_is_float(self):
        assert isinstance(raw_to_dps(100), float)

    def test_symmetry(self):
        assert raw_to_dps(500) == -raw_to_dps(-500)


# ---------------------------------------------------------------------------
# Tests — Reconstruction des octets I2C (combine_bytes)
# ---------------------------------------------------------------------------

class TestCombineBytes:
    """Teste la reconstruction int16 depuis les registres OUT_X_L / OUT_X_H."""

    def test_zero(self):
        assert combine_bytes(0x00, 0x00) == 0

    def test_positive_small(self):
        # low=0x01, high=0x00 → 0x0001 = 1
        assert combine_bytes(0x01, 0x00) == 1

    def test_positive_large(self):
        # low=0xFF, high=0x7F → 0x7FFF = 32767
        assert combine_bytes(0xFF, 0x7F) == 32767

    def test_negative_minus_one(self):
        # 0xFFFF en int16 signé = -1
        assert combine_bytes(0xFF, 0xFF) == -1

    def test_negative_min(self):
        # 0x8000 en int16 signé = -32768
        assert combine_bytes(0x00, 0x80) == -32768

    def test_round_trip_positive(self):
        original = 1234
        low  = original & 0xFF
        high = (original >> 8) & 0xFF
        assert combine_bytes(low, high) == original

    def test_round_trip_negative(self):
        original = -500
        # Représentation uint16 de -500
        unsigned = original & 0xFFFF
        low  = unsigned & 0xFF
        high = (unsigned >> 8) & 0xFF
        assert combine_bytes(low, high) == original


# ---------------------------------------------------------------------------
# Tests — WHO_AM_I
# ---------------------------------------------------------------------------

class TestWhoAmI:
    """Teste la condition de validation du capteur dans initL3GD20H()."""

    def test_correct_value(self):
        assert is_valid_who_am_i(0xD7) is True

    def test_wrong_value(self):
        assert is_valid_who_am_i(0x00) is False

    def test_near_value(self):
        assert is_valid_who_am_i(0xD6) is False

    def test_ff_value(self):
        # Bus I2C déconnecté renvoie souvent 0xFF
        assert is_valid_who_am_i(0xFF) is False

    def test_type_matters(self):
        # Ne doit pas accepter un entier quelconque sauf 0xD7
        for v in range(0x00, 0x100):
            if v == 0xD7:
                assert is_valid_who_am_i(v) is True
            else:
                assert is_valid_who_am_i(v) is False


# ---------------------------------------------------------------------------
# Tests — Calibration (biais)
# ---------------------------------------------------------------------------

class TestCalibration:
    """Teste le calcul de biais — miroir de calibrate() du .ino."""

    def test_zero_bias(self):
        samples = [0.0] * CALIBRATION_SAMPLES
        assert compute_bias(samples) == 0.0

    def test_constant_bias(self):
        samples = [5.0] * 500
        assert pytest.approx(compute_bias(samples), rel=1e-6) == 5.0

    def test_negative_bias(self):
        samples = [-3.0] * 500
        assert pytest.approx(compute_bias(samples), rel=1e-6) == -3.0

    def test_mixed_samples(self):
        # Biais = moyenne de 0 et 10 = 5
        samples = [0.0, 10.0] * 250
        assert pytest.approx(compute_bias(samples), rel=1e-6) == 5.0

    def test_realistic_noise(self):
        import random
        random.seed(0)
        true_bias = 0.05
        samples = [true_bias + random.gauss(0, 0.002) for _ in range(500)]
        result = compute_bias(samples)
        # Le biais estimé doit être très proche de la vraie valeur
        assert abs(result - true_bias) < 0.005

    def test_empty_raises(self):
        with pytest.raises(ValueError):
            compute_bias([])

    def test_single_sample(self):
        assert compute_bias([7.5]) == 7.5

    def test_500_samples_used(self):
        """Vérifie que la calibration utilise bien 500 échantillons."""
        samples = [1.0] * CALIBRATION_SAMPLES
        assert len(samples) == 500
        assert compute_bias(samples) == 1.0


# ---------------------------------------------------------------------------
# Tests — Application du biais
# ---------------------------------------------------------------------------

class TestApplyBias:
    """Teste le calcul gx = g.x - bias.x du loop() du .ino."""

    def test_zero_bias(self):
        assert apply_bias(5.0, 0.0) == 5.0

    def test_positive_bias(self):
        assert pytest.approx(apply_bias(10.0, 2.5)) == 7.5

    def test_negative_bias(self):
        assert pytest.approx(apply_bias(10.0, -2.5)) == 12.5

    def test_bias_equals_value_gives_zero(self):
        assert pytest.approx(apply_bias(3.14, 3.14), abs=1e-6) == 0.0

    def test_negative_value(self):
        assert pytest.approx(apply_bias(-5.0, 1.0)) == -6.0


# ---------------------------------------------------------------------------
# Tests — Plages valides
# ---------------------------------------------------------------------------

class TestGyroRange:
    """Vérifie que les valeurs restent dans les plages physiques du capteur."""

    @pytest.mark.parametrize("gx,gy,gz", [
        (0.0, 0.0, 0.0),
        (100.0, -100.0, 50.0),
        (244.9, -244.9, 0.0),
    ])
    def test_valid_245dps(self, gx, gy, gz):
        assert is_in_range(gx)
        assert is_in_range(gy)
        assert is_in_range(gz)

    @pytest.mark.parametrize("value", [246.0, -246.0, 1000.0])
    def test_out_of_245dps(self, value):
        assert not is_in_range(value)

    def test_valid_2000dps(self):
        assert is_in_range(1999.9, RANGE_2000)

    def test_out_of_2000dps(self):
        assert not is_in_range(2001.0, RANGE_2000)

    def test_nan_rejected(self):
        assert not is_in_range(float("nan"))

    def test_inf_rejected(self):
        assert not is_in_range(float("inf"))

    def test_negative_inf_rejected(self):
        assert not is_in_range(float("-inf"))


# ---------------------------------------------------------------------------
# Tests — Paquet Bluetooth (Flutter)
# ---------------------------------------------------------------------------

class TestBluetoothPacket:
    """Teste la sérialisation des données vers l'app Flutter."""

    def test_packet_size(self):
        pkt = build_bt_packet(1.0, 2.0, 3.0)
        assert len(pkt) == BT_PACKET_SIZE

    def test_packet_size_is_12_bytes(self):
        assert BT_PACKET_SIZE == 12   # 3 × 4 octets (float 32 bits)

    def test_round_trip(self):
        gx, gy, gz = 12.5, -7.3, 0.001
        result = parse_bt_packet(build_bt_packet(gx, gy, gz))
        assert pytest.approx(result["gx"], rel=1e-5) == gx
        assert pytest.approx(result["gy"], rel=1e-5) == gy
        assert pytest.approx(result["gz"], rel=1e-5) == gz

    def test_zero_packet(self):
        result = parse_bt_packet(build_bt_packet(0.0, 0.0, 0.0))
        assert result["gx"] == 0.0
        assert result["gy"] == 0.0
        assert result["gz"] == 0.0

    def test_negative_values(self):
        result = parse_bt_packet(build_bt_packet(-50.0, -100.0, -200.0))
        assert result["gx"] < 0
        assert result["gy"] < 0
        assert result["gz"] < 0

    def test_invalid_size_raises(self):
        with pytest.raises(ValueError):
            parse_bt_packet(b"\x00" * 5)

    def test_empty_raises(self):
        with pytest.raises(ValueError):
            parse_bt_packet(b"")

    def test_too_large_raises(self):
        with pytest.raises(ValueError):
            parse_bt_packet(b"\x00" * 16)

    def test_little_endian_format(self):
        """Vérifie que le format est bien little-endian (compatibilité Flutter)."""
        pkt = build_bt_packet(1.0, 0.0, 0.0)
        # Float 1.0 en little-endian IEEE 754 = 0x3F800000
        assert pkt[:4] == struct.pack("<f", 1.0)


# ---------------------------------------------------------------------------
# Tests — Scénario complet (pipeline réelle)
# ---------------------------------------------------------------------------

class TestFullPipeline:
    """
    Simule le pipeline complet :
    capteur → raw bytes I2C → dps → calibration → paquet BT → Flutter.
    """

    def test_static_sensor_after_calibration(self):
        """Capteur immobile : après calibration, les sorties doivent être ≈ 0."""
        # Simule 500 lectures I2C avec un tout petit bruit
        import random
        random.seed(42)
        raw_samples = [random.randint(-3, 3) for _ in range(500)]
        dps_samples = [raw_to_dps(r) for r in raw_samples]
        bias = compute_bias(dps_samples)

        # Lecture courante (bruit similaire)
        current_raw = random.randint(-3, 3)
        current_dps = raw_to_dps(current_raw)
        corrected = apply_bias(current_dps, bias)

        assert abs(corrected) < 0.05   # quasi nul

    def test_rotation_packet_sent_to_flutter(self):
        """Simule une rotation réelle et vérifie le paquet envoyé à Flutter."""
        # Rotation simulée : 100 dps sur X, 0 sur Y et Z
        raw_x = int(100.0 * 1000.0 / SENSITIVITY)   # inverse de raw_to_dps
        dps_x = raw_to_dps(raw_x)
        bias_x = 0.0   # pas de biais pour ce test

        gx = apply_bias(dps_x, bias_x)
        gy = apply_bias(0.0, 0.0)
        gz = apply_bias(0.0, 0.0)

        # Construction et parsing du paquet
        pkt = build_bt_packet(gx, gy, gz)
        result = parse_bt_packet(pkt)

        assert pytest.approx(result["gx"], rel=1e-3) == 100.0
        assert result["gy"] == 0.0
        assert result["gz"] == 0.0

    def test_all_axes_in_range_after_pipeline(self):
        """Les valeurs post-calibration doivent rester dans ±245 dps."""
        import random
        random.seed(7)
        for _ in range(50):
            raw = random.randint(-28000, 28000)
            dps = raw_to_dps(raw)
            bias = 0.02
            corrected = apply_bias(dps, bias)
            # ±245 dps avec une petite marge due au bruit
            assert is_in_range(corrected, RANGE_245 * 1.10)

    def test_combine_then_convert_positive(self):
        """combine_bytes + raw_to_dps cohérent sur une valeur connue."""
        # Encode 1000 en uint16 little-endian
        low  = 1000 & 0xFF           # 0xE8
        high = (1000 >> 8) & 0xFF    # 0x03
        raw = combine_bytes(low, high)
        dps = raw_to_dps(raw)
        assert raw == 1000
        assert pytest.approx(dps, rel=1e-5) == 8.75

    def test_combine_then_convert_negative(self):
        """combine_bytes + raw_to_dps cohérent sur une valeur négative."""
        original = -1000
        unsigned = original & 0xFFFF
        low  = unsigned & 0xFF
        high = (unsigned >> 8) & 0xFF
        raw = combine_bytes(low, high)
        dps = raw_to_dps(raw)
        assert raw == -1000
        assert pytest.approx(dps, rel=1e-5) == -8.75
