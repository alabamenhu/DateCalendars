use Date::Calendars::CalendarDate;

sub EXPORT {
    Map.new:
        'Date' => CalendarDate;
}

