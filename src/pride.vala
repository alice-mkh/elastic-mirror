// This file is part of Elastic. License: GPL-3.0+.

// Adapted from Warp, source:
// https://gitlab.gnome.org/World/warp/-/blob/cb6c29013fb96358a871087029754dfdc102335c/src/ui/pride.rs
// https://gitlab.gnome.org/World/warp/-/blob/cb6c29013fb96358a871087029754dfdc102335c/data/resources/style.css#L52-163

[GtkTemplate (ui = "/app/drey/Elastic/preferences-dialog.ui")]
public enum Elastic.Season {
    // Days

    // Intersex Awareness Day, Intersex Day Of Remembrance
    INTERSEX,
    // International Lesbian Day, Lesbian Visibility Week
    LESBIAN,
    // World AIDS Day
    AIDS,
    // Autistic Pride Day
    AUTISM,
    // Pansexual and Panromantic Awareness and Visibility Day
    PAN,

    // Weeks

    // Trans Awareness Week / TDOV / TDOR
    TRANS,
    // Aromantic Spectrum Awareness Week
    ARO,
    // Ace Week
    ACE,
    // Bisexual Awareness Week, Bi Visibility Day
    BI,
    // Non-Binary Awareness Week
    NON_BINARY,

    // Months

    // Pride Month
    PRIDE,
    // Disability Pride Month
    DISABILITY,
    // Black History Month
    BLACK_HISTORY;

    public static Season[] all () {
        return {
            INTERSEX, LESBIAN, AIDS, AUTISM, PAN,
            TRANS, ARO, ACE, BI, NON_BINARY,
            PRIDE, DISABILITY, BLACK_HISTORY
        };
    }

    private inline bool is_lesbian_week (int year, int month, int day) {
        // The week around 26th April (Monday - Sunday)

        var current = new DateTime.local (year, month, day, 0, 0, 0);
        int day_of_year = current.get_day_of_year ();

        var april_26 = new DateTime.local (year, 4, 26, 0, 0, 0);
        int weekday = april_26.get_day_of_week () - 1;
        int april_26_day_of_year = april_26.get_day_of_year ();

        int start = april_26_day_of_year - weekday;
        int end = start + 6;

        print ("WTF %d %d %d %d\n", day_of_year, april_26_day_of_year, start, end);


        return day_of_year >= start && day_of_year <= end;
    }

    private inline bool is_aro_week (int year, int month, int day) {
        // The week following 14th February (Sunday - Saturday)

        var february_14 = new DateTime.local (year, 2, 14, 0, 0, 0);
        int weekday = february_14.get_day_of_week () % 7; // start from sunday
        int start = 14 + 7 - weekday;
        int end = start + 6;

        return month == 2 && day >= start && day <= end;
    }

    private inline bool is_ace_week (int year, int month, int day) {
        // Last full week of October, starting on Sunday

        var last_day_october = new DateTime.local (year, 10, 31, 0, 0, 0);
        int weekday = last_day_october.get_day_of_week () % 7; // start from sunday
        int start = (weekday == 6) ? (31 - 7) : (31 - weekday - 7);
        int end = start + 6;

        return month == 10 && day >= start && day <= end;
    }

    private inline bool is_non_binary_week (int year, int month, int day) {
        // The week, starting Sunday/Monday, surrounding 14 July
        // We will just start on Sunday and end on Monday, so 8 days

        var july_14 = new DateTime.local (year, 7, 14, 0, 0, 0);
        int weekday = july_14.get_day_of_week () % 7; // start from sunday
        int start = 14 - weekday;
        int end = start + 7;

        return month == 7 && day >= start && day <= end;
    }

    public bool is_season (DateTime date) {
        int month = date.get_month ();
        int day = date.get_day_of_month ();
        int year = date.get_year ();

        switch (this) {
            case INTERSEX:
                return (month == 10 && day == 26) ||
                       (month == 11 && day == 8);
            case LESBIAN:
                return (month == 10 && day == 8) ||
                       is_lesbian_week (year, month, day);
            case AIDS:
                return month == 12 && day == 1;
            case AUTISM:
                return month == 6 && day == 18;
            case PAN:
                return month == 5 && day == 24;
            case TRANS:
                return (month == 11 && day >= 13 && day <= 19) || // Awareness week
                       (month == 11 && day == 20) || // TDOR
                       (month == 3 && day == 31); // TDOV
            case ARO:
                return is_aro_week (year, month, day);
            case ACE:
                return is_ace_week (year, month, day);
            case BI:
                return month == 9 && day >= 16 && day <= 23;
            case NON_BINARY:
                return is_non_binary_week (year, month, day);
            case PRIDE:
                return month == 6;
            case DISABILITY:
                return month == 7;
            case BLACK_HISTORY:
                return month == 2 || month == 10;
            default:
                assert_not_reached ();
        }
    }

    public static Season? get_for_date (DateTime date) {
        foreach (var season in all ()) {
            if (season.is_season (date))
                return season;
        }

        return null;
    }

    public static Season? get_current () {
        return get_for_date (new DateTime.now_local ());
    }

    public string[] get_colors () {
        switch (this) {
            case INTERSEX:
                return {
                    "#FFD800",
                    "#7902AA",
                };
            case LESBIAN:
                return {
                    "#D52D00",
                    "#EF7627",
                    "#FF9A56",
                    "#FFFFFF",
                    "#D162A4",
                    "#B55690",
                    "#A30262",
                };
            case AIDS:
                return {
                    "#FFFFFF",
                    "#D11113",
                    "#FFFFFF",
                    "#D11113",
                    "#FFFFFF",
                };
            case AUTISM:
                return {
                    "#E53043",
                    "#F68347",
                    "#FAC857",
                    "#FAC857",
                    "#99D671",
                    "#21AE75",
                };
            case PAN:
                return {
                    "#FF218C",
                    "#FFD800",
                    "#21B1FF",
                };
            case TRANS:
                return {
                    "#5BCEFA",
                    "#F5A9B8",
                    "#FFFFFF",
                    "#F5A9B8",
                    "#5BCEFA",
                };
            case ARO:
                return {
                    "#3DA542",
                    "#A8D377",
                    "#FEFEFE",
                    "#A9A9A9",
                    "#000000",
                };
            case ACE:
                return {
                    "#000000",
                    "#A3A3A3",
                    "#FFFFFF",
                    "#800080",
                };
            case BI:
                return {
                    "#D60270",
                    "#D60270",
                    "#9B4F96",
                    "#0038A8",
                    "#0038A8",
                };
            case NON_BINARY:
                return {
                    "#FFF534",
                    "#FFFFFF",
                    "#995ACF",
                    "#2E2E2E",
                };
            case PRIDE:
                return {
                    "#E40303",
                    "#FF8C00",
                    "#FFED00",
                    "#008026",
                    "#24408E",
                    "#732982",
                };
            case DISABILITY:
                return {
                    "#585858",
                    "#585858",
                    "#CF7280",
                    "#EEDF77",
                    "#E9E9E9",
                    "#7AC1E0",
                    "#3AAF7D",
                    "#585858",
                    "#585858",
                };
            case BLACK_HISTORY:
                return {
                    "#000000",
                    "#C31F1E",
                    "#F9CA00",
                    "#1C6935",
                };
            default:
                assert_not_reached ();
        }
    }
}
