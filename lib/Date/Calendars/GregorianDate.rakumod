unit class Date::Calendars::GregorianDate;
    use Date::Calendars::CalendarDate;
    use Date::Calendars::Algorithms :gregorian, :days;
    also is CalendarDate;


method new(:$year, :$month = 1, :$day = 1, :$era = 1) {
    my $astronomical-year = do given $era {
        when 1 { $year }
        when 0 { die "Invalid year" if $year ≤ 0;
                 -$year + 1 }
        default { die "Invalid era" }
    }
    self.bless: year     => $astronomical-year,
                month    => $month,
                day      => $day,
                era      => ($astronomical-year > 0 ?? 1 !! 0),
                calendar => 'gregorian'
}


# Leap year is calculated via CC function
method is-leap-year {
    gregorian-leap-year self.year
}

method day-of-month {
    self.day
}

# Day of week uses universal CC function after converting from gregorian.
# Note that Raku counting goes 1..7, but CC function returns 0..6, where 7==0
method day-of-week {
    my $day = day-of-week-from-fixed fixed-from-gregorian (self.year, self.month, self.day);
    $day ?? $day !! 7 # Raku uses 1-7, CC:UD uses 0-6.
}

# Simply calculated by determining the fixed day between
method day-of-year  {
    gregorian-date-difference(
            (self.year - 1, 12, 31),
            (self.year, self.month, self.day)
    )
}

# For Gregorian, leap year status determines the days
method days-in-year {
    self.is-leap-year ?? 366 !! 365
}

# Can be 28, 29, 30, or 31
method days-in-month {
    last-day-of-gregorian-month(self.year, self.month)
}

# Always 7 in Gregorian
method days-in-week {
    7
}

# Core Raku intends for this to align with ISO semantics
method week { self.week-year, self.week-number }
method week-number {
    my $rd = fixed-from-gregorian((self.year, self.month, self.day));
    my $week-start = nth-kday(1, 1, fixed-from-gregorian((self.year, 1, 4)));
    ($rd - $week-start) div 7 + 1
}
method week-year {
    my $rd = fixed-from-gregorian((self.year, self.month, self.day));
    my $week-start = nth-kday(1, 1, fixed-from-gregorian((self.year, 1, 4)));
    $rd ≥ $week-start ?? self.year !! self.year - 1
}
method weekday-of-month { (self.day + 6) div 7  }

# Days since MJD epoch which could be hardcoded in the future
method daycount {
    date-difference(
        fixed-from-gregorian((1858, 11, 17)), # mjd epoch
        fixed-from-gregorian((self.year, self.month, self.day)),
    )
}