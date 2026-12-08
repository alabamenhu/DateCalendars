unit class Date::Calendars::PersianDate;
    use Date::Calendars::CalendarDate;
    use Date::Calendars::Algorithms :persian, :julian, :days;
    also is CalendarDate;

method new(:$year, :$month = 1, :$day = 1, :$era = 1) {
    my $astronomical-year = do given $era {
        when 1 {  $year }
        when 0 { -$year }
        default { die "Invalid era" }
    }
    self.bless: year     => $astronomical-year,
                month    => $month,
                day      => $day,
                era      => ($astronomical-year > 0 ?? 1 !! 0),
                calendar => 'persian'
}

method is-leap-year { False; } # todo fix persian-leap-year self.year }
method day-of-month { self.day }
method day-of-week  {
    my $day = day-of-week-from-fixed fixed-from-persian (self.year, self.month, self.day);
    $day ?? $day !! 7 # Raku uses 1-7, CC:UD uses 0-6.
}
method day-of-year  {
    date-difference(
            fixed-from-persian((self.year - 1, 12, 31)),
            fixed-from-persian((self.year, self.month, self.day))
    )
}
method days-in-year {
    date-difference(
            fixed-from-persian((self.year, 1, 1)),
            fixed-from-persian((self.year + 1, 1, 1))
    )
}
method days-in-month {
    date-difference(
            fixed-from-persian((self.year, self.month, 1)),
            fixed-from-persian((self.year + (self.month div 12), (self.month mod 12 + 1), 1))
    )
}
method days-in-week { 7 }
method week { self.week-year, self.week-number }
method week-number {
    my $rd = fixed-from-persian((self.year, self.month, self.day));
    my $week-start = nth-kday(1, 1, fixed-from-persian((self.year, 1, 4)));
    ($rd - $week-start) div 7 + 1
}
method week-year {
    my $rd = fixed-from-persian((self.year, self.month, self.day));
    my $week-start = nth-kday(1, 1, fixed-from-persian((self.year, 1, 4)));
    $rd ≥ $week-start ?? self.year !! self.year - 1
}
method weekday-of-month { (self.day + 6) div 7  }
method daycount {
    date-difference(
        fixed-from-julian((1858, 11, 5)), # mjd epoch, in Julian calendar
        fixed-from-persian((self.year, self.month, self.day)),
    )
}
