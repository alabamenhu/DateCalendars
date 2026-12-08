# Even though this class `is` a Date, we mask all core methods.
# This incurs an overhead at the moment double storing some attributes
# and will be fixed later by direct accessing attributes to run around
# checks on lengths.

unit class CalendarDate
    is Date
    is export;


# New attributes
has Int:D $.cycle     = 0;
has Int:D $.era       = 0;
has Str:D $.calendar  is required;

# Cache storage for different calendar types.
my %calendar-types;
multi method new(|args) {

    # Grab the calendar name.
    # Default to Gregorian if not present
    my $calendar-name := args<calendar>.tc // 'Gregorian';

    # If we've seen the calendar before, the type should be stored
    # in our hash.  Otherwise, attempt to load it (this gets around
    # the circular loading problem while allowing us to have many
    # different calendar types without loading all at runtime).
    # Todo: handle lack of type

    my $calendar-type = %calendar-types{$calendar-name}:exists
        ?? %calendar-types{$calendar-name}
        !! do {
            # If a real calendar, should be found here
            my $calendar-module = "Date::Calendars::" ~ $calendar-name.split('-')>>.tc.join ~ 'Date';

            # If there's a problem, attempt to give a good message
            CATCH {
                when X::CompUnit::UnsatisfiedDependency {
                    .specification eq $calendar-module
                        ?? die "Unknown calendar '$calendar-name'"
                        !! .rethrow;
                }
            }

            # Finally, load the class from the module and cache it for later use
            %calendar-types{$calendar-name} = (require ::($calendar-module));
        };

    # Call the specific new on the type object
    $calendar-type.new(|args)
}

# These methods must be implemented by each calendar
method is-leap-year     { ... }
method day-of-month     { ... }
method day-of-week      { ... }
method day-of-year      { ... }
method days-in-year     { ... }
method days-in-month    { ... }
method days-in-week     { ... } # Not in CORE::Date!
method week             { ... }
method week-number      { ... }
method week-year        { ... }
method weekday-of-month { ... }
method daycount         { ... }
method earlier          { ... }
method later            { ... }

# Actually implemented
method yyyy-mm-dd(Str $sep = '-') {
    sprintf("%04d%s%02d%s%02d", self.year, $sep, self.month, $sep, self.day)
}
method mm-dd-yyyy(Str $sep = '-') {
    sprintf("%02d%s%02d%s%04d", self.month, $sep, self.day, $sep, self.year)
}
method dd-mm-yyyy(Str $sep = '-') {
    sprintf("%02d%s%02d%s%04d", self.day, $sep, self.month, $sep, self.year)
}