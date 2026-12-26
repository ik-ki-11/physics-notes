"""Rational specifications used by the integer and Gaussian certificates."""

# Energy is a real budget. These adjacent integers bracket its 5% threshold.
BELOW, ABOVE = 8_349_626, 8_349_627
UNIT = 10**10
PAIR = 32_897_072_539  # divided by UNIT, slightly below 2 Phi^-1(.95)
TRI = (489, 659, 26)  # zero-based lexicographic order
SIDES = (32_897_340_000, 67_980_000_000, 62_340_000_000)  # 01,12,20
LOG = ("0", "-0.0000313268", "-8.93677813")
PULSE = (-499539147318850, 10**15, -774109428231194)
# At BELOW this direction passes every binary test but fails the joint one.
PAIRWISE = (-499539060160, 10**12, -774109366206)

# Two branches selected by one fair bit, at the same hard per-launch cap.
FLIP_LOW, FLIP_HIGH = 5_409_774, 5_430_000
FLIP_NORMAL = 25_631_031_310  # below 2 Phi^-1(.90), same UNIT as above
FLIP_SPECIAL = 29_264_051_924  # below Phi^-1(.90) + Phi^-1(.95)
FIXED_LABEL = 659  # invariant under all marked station rotations/reflections
FLIP_PULSE = (-5011624, 10**7, -7748061)
# For these ordered pairs only, measure the boundary from the first mean
# toward the second in noise standard deviations, in units of 0.0001.
CUTS = {
    (489, 659): 12847,
    (26, 489): 13500,
    (26, 659): 23500,
    (707, 168): 12900,
    (198, 122): 12840,
    (274, 180): 14000,
    (320, 25): 12930,
    (575, 659): 20000,
    (575, 489): 20000,
    (238, 254): 25000,
    (238, 315): 25000,
    (276, 254): 34500,
    (718, 284): 40000,
}
