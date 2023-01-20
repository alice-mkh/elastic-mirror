// This file is part of Spring Editor. License: GPL-3.0+.

namespace SpringEditor.Utils {
    private double damping_to_damping_ratio (double damping, double mass, double stiffness) {
        double critical_damping = 2 * Math.sqrt (mass * stiffness);

        return damping / critical_damping;
    }

    private double damping_ratio_to_damping (double damping_ratio, double mass, double stiffness) {
        double critical_damping = 2 * Math.sqrt (mass * stiffness);

        return damping_ratio * critical_damping;
    }
}
