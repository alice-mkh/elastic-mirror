// This file is part of Spring Editor. License: GPL-3.0+.

namespace SpringEditor.Utils {
    public const double DEFAULT_DAMPING = 10;
    public const double DEFAULT_MASS = 1;
    public const double DEFAULT_STIFFNESS = 100;
    public const double DEFAULT_EPSILON = 0.001;
    public const double DEFAULT_VELOCITY = 0;

    public double damping_to_damping_ratio (double damping, double mass, double stiffness) {
        double critical_damping = 2 * Math.sqrt (mass * stiffness);

        return damping / critical_damping;
    }

    public double damping_ratio_to_damping (double damping_ratio, double mass, double stiffness) {
        double critical_damping = 2 * Math.sqrt (mass * stiffness);

        return damping_ratio * critical_damping;
    }
}
