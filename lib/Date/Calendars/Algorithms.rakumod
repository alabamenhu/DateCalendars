# MODULE ORGANIZATION
# The organization of functions may eventually be modified, including placing
# them in multiple sub-modules, and pulling all algorithms out into a separate
# module entirely.  Rely on them at your own risk until v1.0.
#
# CODE STYLE
# In general, this code keeps as closely as possible to the lisp code (with
# obvious syntactical adjustments), but avoids using fancier Raku syntax
# except when readability is improved.  For instance, given the lisp
#     (+ a b c d e)
# we prefer the Raku
#     [+] $a, $b, $c, $d, $e
#
# TYPE INFORMATION
# The original code is effectively typeless, although nominal types are given.
# In the interest of keeping this code light and performant, only integers and
# lists will be used.  This means that the date type which consists of three
# elements will simply be
#     ($year,$month,$day)
# When appropriate, signatures will employ deconstruction:
#     sub foo (@date ($year,$month,$day)) { ... }
# Variables are named identically to the lisp code, which also functions to give
# type-ish information.

unit module Algorithms;

# UTILITY FUNCTIONS
# §1.29, typeset as 𝒙 mod [1..𝒚]
sub amod($x, $y) {
    $y + ($x mod -$y)
}
# §1.30, typeset as 𝒙 mod [𝒂..𝒃)
sub mod3($x, $a, $b) {
    $a == $b
        ?? $x
        !! $a + ($x - $a) mod ($b - $a)
}
# §1.16; gives the sign of the value as an integer
sub sign($y) {
    $y < 0
        ?? -1
        !! $y > 0
            ?? 1
            !! 0
}


# There likely isn't any reason to change this value and thus rd is basically
# a noop, however, it is included for fielty to the calendrical calculations
# algorithms.
constant EPOCH = 0;


# §1.1
sub rd($t) {$t - EPOCH }

# §1.53-59
constant sunday    = 0;
constant monday    = 1;
constant tuesday   = 2;
constant wednesday = 3;
constant thursday  = 4;
constant friday    = 5;
constant saturday  = 6;

# §§1.3-5; Julian Date
constant jd-epoch = rd -1721424.5;
sub moment-from-jd($jd) { $jd + jd-epoch }
sub jd-from-moment($t ) { $t - jd-epoch  }

# §§1.6-8; Modified Julian Date
constant mjd-epoch = rd 678576;
sub fixed-from-mjd($mjd) { $mjd + mjd-epoch }
sub mjd-from-fixed($date) { $date - mjd-epoch }

# §§1.9-11; Unix Calendar
constant unix-epoch = rd 719163;
sub moment-from-unix($s) {unix-epoch + $s / 24 / 60 / 60 }
sub unix-from-moment($t) {24 * 60 * 60 *($t - unix-epoch)}

#
sub fixed-from-moment($t) { floor $t}
sub fixed-from-jd($jd) { floor moment-from-jd $jd }
sub jd-from-fixed($date) { jd-from-moment $date }

sub round($x) {floor $x + 0.5 }

# §1.18
sub time-from-moment($t) { $t mod 1 }


# Egyptian calendar
constant egyptian-epoch = fixed-from-jd(1448638);
sub fixed-from-egyptian(@date ($year,$month,$day)) {
    egyptian-epoch + 365 * ($year - 1) + 30 * ($month - 1) + $day - 1
}
sub egyptian-from-fixed($date) {
    my $days = $date - egyptian-epoch;
    my $year = floor($days/365) + 1;
    my $month = floor((1/30)*($days mod 365)) + 1;
    my $day = $days - 365 * ($year - 1) - 30 * ($month - 1) + 1;
    ($year, $month, $day)
}

# Armenian calendar
constant armenian-epoch = 201443;
sub fixed-from-armenian($date) {
    armenian-epoch + fixed-from-egyptian($date) - egyptian-epoch
}
sub armenian-from-fixed($date) {
    egyptian-from-fixed($date + egyptian-epoch - armenian-epoch)
}

################################
#       DAY OF WEEK ALGOS      #
################################
#        §1.60,62,65-68        #
#      §2.33-35* in CC:UE      #
################################
#    k is day of week (0-6)    #
# nthkday first-kday last-kday #
#  modified to accept a fixed  #
#   date instead of Gregorian  #
################################
sub day-of-week-from-fixed($date) is export(:days) { $date mod 7 }
sub kday-on-or-before($k, $date)  is export(:days) { $date - day-of-week-from-fixed($date-$k) }
sub kday-on-or-after($k, $date)   is export(:days) { kday-on-or-before($k, $date + 6) }
sub kday-nearest($k, $date)       is export(:days) { kday-on-or-before($k, $date + 3) }
sub kday-before($k, $date)        is export(:days) { kday-on-or-before($k, $date - 1) }
sub kday-after($k, $date)         is export(:days) { kday-on-or-before($k, $date + 7) }
sub nth-kday($n, $k, $date) is export(:days) {
    if    ($n > 0) { 7 * $n + kday-before($k, $date) }
    elsif ($n < 0) { 7 * $n + kday-after( $k, $date) }
    else           { die "Requesting the zero-th day of the week relative to a date doesn't make sense"; }
}
sub first-kday($k, $date) is export(:days) { nth-kday  1, $k, $date }
sub last-kday( $k, $date) is export(:days) { nth-kday -1, $k, $date }

# The original book algorithm (§2.24) has been modified to be accept
# a generic date instead of a gregorian date that is converted to fixed.
sub date-difference($date1, $date2) is export(:gregorian, :julian, :coptic) {
    $date2 - $date1
}

############################
#    GREGORIAN CALENDAR    #
############################
#     §2.3-33 in CC:UE     #
############################
constant gregorian-epoch = rd 1;

constant january   = 1;
constant february  = 2;
constant march     = 3;
constant april     = 4;
constant may       = 5;
constant june      = 6;
constant july      = 7;
constant august    = 8;
constant september = 9;
constant october   = 10;
constant november  = 11;
constant december  = 12;
sub gregorian-leap-year($g-year) is export(:gregorian) {
    $g-year mod 4 == 0
    && $g-year mod 400 != 100|200|300
}
sub fixed-from-gregorian($g-date ($year, $month, $day)) is export(:gregorian) {
    (gregorian-epoch - 1) # Days before start of calendar
    + (365 * ($year - 1))   # ordinary days since epoch
    + (($year - 1) div 4)   # leap days since epoch
    - ($year - 1) div 100   # century years since epoch
    + ($year - 1) div 400   # years since epoch divisible by 400
    + (367 * $month - 362) div 12
    + (
        $month <= 2
            ?? 0
            !! gregorian-leap-year($year)
                ?? -1
                !! -2
      )
    + $day
}
sub gregorian-new-year(  $g-year) is export(:gregorian) { fixed-from-gregorian ($g-year, 1, 1) }
sub gregorian-year-end(  $g-year) is export(:gregorian) { fixed-from-gregorian ($g-year, 12, 31) }
sub gregorian-year-range($g-year) is export(:gregorian) { gregorian-new-year($g-year), gregorian-year-end($g-year) }
sub gregorian-year-from-fixed($date) is export(:gregorian) {
    my $d0   = $date - gregorian-epoch;
    my $n400 = $d0 div 146097;
    my $d1   = $d0 mod 146097;
    my $n100 = $d1 div 36524;
    my $d2   = $d1 mod 36524;
    my $n4   = $d2 div 1461;
    my $d3   = $d2 mod 1461;
    my $n1   = $d3 div 365;

    my $year = 400 * $n400 + 100 * $n100 + 4 * $n4 + $n1;
    $n100 == 4 || $n1 == 4
        ?? $year
        !! $year + 1
}
sub gregorian-from-fixed($date) is export(:gregorian) {
    my $year = gregorian-year-from-fixed $date;
    my $prior-days = $date - gregorian-new-year($year);
    my $correction = $date < fixed-from-gregorian( ($year, march, 1) )
                    ?? 0
                    !! gregorian-leap-year($year)
                        ?? 1
                        !! 2;
    my $month = (12 * ($prior-days + $correction) + 373) div 367;
    my $day = $date - fixed-from-gregorian( ($year, $month, 1) ) + 1;
    ($year,$month,$day)
}
sub gregorian-date-difference($g-date1, $g-date2) is export(:gregorian) {
    fixed-from-gregorian($g-date2) - fixed-from-gregorian($g-date1)
}
sub day-number($g-date) is export(:gregorian) {
    gregorian-date-difference(
        @($g-date[0] - 1, december, 31),
        $g-date
    )
}
sub days-remaining($g-date) is export(:gregorian) {
    gregorian-date-difference(
        $g-date,
        @($g-date[0], december, 31)
    )
}
sub last-day-of-gregorian-month($g-year, $g-month) is export(:gregorian) {
    gregorian-date-difference(
        ($g-year, $g-month, 1),
        (
            $g-month == 12 ?? $g-year + 1 !! $g-year,
            amod($g-month + 1, 12),
            1
        )
    )
}

############################
#     JULIAN CALENDAR      #
############################
#     §3.1-3 in CC:UE      #
############################
constant julian-epoch is export(:julian) = fixed-from-gregorian( (0, december, 30) );
sub bce($n) {-$n}
sub ce( $n) { $n}
sub julian-leap-year($j-year) is export(:julian) {
    ($j-year > 0 ?? 0 !! 3) == ($j-year mod 4)
}
sub fixed-from-julian($j-date ($year,$month,$day)) is export(:julian) {
    my $y = $year < 0 ?? $year + 1 !! $year;
    [+] julian-epoch - 1,
        ($y - 1) * 365,
        ($y - 1) div 4,
        (($month * 367) - 362) div 12,
        ($month <= 2
            ?? 0
            !! julian-leap-year($year)
                ?? -1
                !! -2
        ),
        $day;
}
sub julian-from-fixed($date) is export(:julian) {
    my $approx = (($date - julian-epoch) * 4 + 1464) div 1461;
    my $year = $approx <= 0 ?? $approx - 1 !! $approx;
    my $prior-days = $date - fixed-from-julian( ($year, january, 1) );
    my $correction =
        $date < fixed-from-julian( ($year, march, 1) )
            ?? 0
            !! julian-leap-year($year)
                ?? 1
                !! 2;
    my $month = (($prior-days + $correction) * 12 + 373) div 367;
    my $day = $date - fixed-from-julian( ($year, $month, 1) ) + 1;
    ($year, $month, $day)
}
##### custom additions #####
sub last-day-of-julian-month($j-year, $j-month) is export(:julian) {
    date-difference(
        fixed-from-julian(($j-year, $j-month, 1)),
        fixed-from-julian((
            $j-month == 12 ?? $j-year + 1 !! $j-year,
            amod($j-month + 1, 12),
            1
        ))
    )
}
sub julian-date-difference($j-date1, $j-date2) is export(:julian) {
    fixed-from-julian($j-date2) - fixed-from-julian($j-date1)
}


############################
#     COPTIC CALENDAR      #
############################
#     §3.1-3 in CC:UE      #
############################
constant coptic-epoch = fixed-from-julian (284, 8, 29);
sub coptic-leap-year($c-year) is export(:coptic) { $c-year mod 4 == 3}
sub fixed-from-coptic($c-date ($year, $month, $day)) is export(:coptic) {
    [+] coptic-epoch,
        -1,
        365 * ($year - 1),
        $year div 4,
        30 * ($month - 1),
        $day
}
sub coptic-from-fixed($date) is export(:coptic) {
    my $year = ((($date - coptic-epoch) * 4) + 1463) div 1461;
    my $month = ($date - fixed-from-coptic(($year, 1, 1))) div 30 + 1;
    my $day = $date - fixed-from-coptic(($year,$month,1)) + 1;
    ($year,$month,$day)
}
##### custom additions #####
sub last-day-of-coptic-month($c-year, $c-month) is export(:coptic) {
    date-difference(
        fixed-from-coptic(($c-year, $c-month, 1)),
        fixed-from-coptic((
            $c-month == 13 ?? $c-year + 1 !! $c-year,
            amod($c-month + 1, 13),
            1
        ))
    )
}

############################
#    ETHIOPIC CALENDAR     #
############################
#     §3.1-3 in CC:UE      #
############################
constant ethiopic-epoch = fixed-from-julian (8, 8, 29);
sub ethiopic-leap-year($e-year) is export(:coptic) { $e-year mod 4 == 3}
sub fixed-from-ethiopic($e-date ($year, $month, $day)) is export(:coptic) {
    ethiopic-epoch + fixed-from-coptic(($year,$month,$day)) - coptic-epoch
}
sub ethiopic-from-fixed($date) is export(:coptic) {
    coptic-from-fixed(
        $date + (coptic-epoch - ethiopic-epoch)
    )
}
##### custom additions #####a
sub last-day-of-ethiopic-month($e-year, $e-month) is export(:coptic) {
    # Is this necessary? It's all 30 except month 13...
    date-difference(
        fixed-from-ethiopic(($e-year, $e-month, 1)),
        fixed-from-ethiopic((
            $e-month == 13 ?? $e-year + 1 !! $e-year,
            amod($e-month + 1, 13),
            1
        ))
    )
}


############################
#    ISLAMIC CALENDAR      #
############################
#     §3.1-3 in CC:UE      #
############################
constant islamic-epoch = fixed-from-julian (622, 7, 16);
sub islamic-leap-year($i-year) is export(:islamic) { ((14 + 11 * $i-year) mod 30) < 11}
sub fixed-from-islamic($i-date ($year, $month, $day)) is export(:islamic) {
    islamic-epoch
    + ($year    - 1)  *  354
    + ($year*11 + 3) div  30
    + ($month   - 1)  *   29
    +  $month        div   2
    +  $day
    -  1
}
sub islamic-from-fixed($date) is export(:islamic) {
    my $year = (($date - islamic-epoch) * 30 + 10646) div 10631;
    my $prior-days = $date - fixed-from-islamic(($year, 1, 1));
    my $month = ($prior-days * 11 + 330) div 325;
    my $day = $date - fixed-from-islamic(($year,$month,1)) + 1;
    ($year, $month, $day)
}

############################
#     HEBREW CALENDAR      #
############################
#     §3.1-3 in CC:UE      #
############################
constant hebrew-epoch is export(:hebrew) = fixed-from-julian (bce(3761), 10, 7);
sub hebrew-leap-year($h-year) is export(:hebrew) { ((1 + 7 * $h-year) mod 19) < 7 }
sub last-month-of-hebrew-year($h-year) is export(:hebrew) { hebrew-leap-year($h-year) ?? 13 !! 12 }
sub hebrew-sabbatical-year($h-year) is export(:hebrew) { $h-year mod 7 == 0 }
sub molad ($h-year, $h-month) is export(:hebrew) {
    my $y = $h-month < 7 ?? $h-year + 1 !! $h-year;
    my $months-elapsed = $h-month - 7 + (($y * 235 - 234) div 19);
    hebrew-epoch + (-876/25920) + $months-elapsed * (29.5 + 793/25920)
}
sub hebrew-calendar-elapsed-days($h-year) is export(:hebrew) {
    my $months-elapsed = ($h-year* 235 - 234) div 19;
    my $parts-elapsed = 12084 + $months-elapsed * 13753;
    my $days = 29 * $months-elapsed + ($parts-elapsed div 25920);
    (3*($days+1) mod 7) < 3
        ?? $days + 1
        !! $days
}
sub hebrew-year-length-correction($h-year) is export(:hebrew) {
    my $ny0 = hebrew-calendar-elapsed-days $h-year - 1;
    my $ny1 = hebrew-calendar-elapsed-days $h-year;
    my $ny2 = hebrew-calendar-elapsed-days $h-year + 1;
    $ny2 - $ny1 == 356
        ?? 2
        !! $ny1 - $ny0 == 382
            ?? 1
            !! 0
}
sub hebrew-new-year($h-year) is export(:hebrew) {
    hebrew-epoch + hebrew-calendar-elapsed-days($h-year) + hebrew-year-length-correction($h-year)
}
sub days-in-hebrew-year($h-year) is export(:hebrew) {
    hebrew-new-year($h-year + 1) - hebrew-new-year($h-year)
}
sub long-marheshvan($h-year) is export(:hebrew){
    my $days = days-in-hebrew-year($h-year);
    $days == 355 || $days == 385
}
sub short-kislev($h-year) is export(:hebrew){
    my $days = days-in-hebrew-year($h-year);
    $days == 353 || $days == 383
}
sub last-day-of-hebrew-month($h-year,$h-month) is export(:hebrew) {
    (   $h-month ==  2 # iyyar
    ||  $h-month ==  4 # tammuz
    ||  $h-month ==  6 # elul
    ||  $h-month == 10 # tevet
    ||  $h-month == 13 # adarii
    || ($h-month == 12 && !hebrew-leap-year($h-year)) # adar
    || ($h-month ==  8 && !long-marheshvan($h-year)) # marheshvan
    || ($h-month ==  9 &&  short-kislev(   $h-year)) # kislev
    )
    ?? 29
    !! 30
}

sub sum(&code, $initial, &condition) {
    my $i = $initial;
    my $sum = 0;
    while condition($i) {
        $sum += code($i++)
    }
    #$sum += code($i++) while condition($i);
    $sum;
}
sub fixed-from-hebrew($h-date ($year, $month, $day)) is export(:hebrew) {
    [+] hebrew-new-year($year),
        $day - 1,
        $month < 7 # tishri
            ??  sum(
                    { last-day-of-hebrew-month $year, $^m },
                    7, # tishri
                    { $^m <= last-month-of-hebrew-year $year }
                ) + sum(
                    { last-day-of-hebrew-month $year, $^m },
                    1, # nisan
                    { $^m < $month}
                )
            !!  sum(
                    { last-day-of-hebrew-month $year, $^m },
                    7, # tishri
                    { $^m < $month}
                );
}
sub next($initial, &condition) {
    my $next = $initial;
    $next++ until condition($next);
    $next;
}
sub final($initial, &condition) {
    my $last = $initial;
    $last++ while condition($last);
    $last - 1;
}
sub hebrew-from-fixed($date) is export(:hebrew) {
    my $approx = (98496 * ($date - hebrew-epoch)) div 35975351;
    my $year = final($approx - 1, {hebrew-new-year($^y) <= $date});
    my $start = $date < fixed-from-hebrew(($year,1,1))
                    ?? 7 # tishri
                    !! 1; # nisan
    my $month = next(
                    $start,
                    {$date <= fixed-from-hebrew(( $year, $^m, last-day-of-hebrew-month($year,$^m)))}
                );
    my $day = $date - fixed-from-hebrew(($year,$month,1)) + 1;
    ($year,$month,$day);
}
###################################################
# ASTRONOMICAL FUNCTIONS NEEDED FOR PERSIAN ET AL #
###################################################
constant mean-tropical-year = 365.242189;
sub hr($hours) { $hours / 24 }
sub angle($d, $m, $s) {
    $d + ($m + $s / 60) / 60;
}
sub obliquity ($tee) {
    my $c = julian-centuries($tee);
    angle(23, 26, 21.448e0)
         + poly($c, (0e0,
                     angle(0, 0, -46.8150e0),
                     angle(0, 0, -0.00059e0),
                     angle(0, 0, 0.001813e0)));
}
sub tan-degrees($theta) {
    tan radians-from-degrees($theta)
}
sub equation-of-time ($tee) {
    my $c = julian-centuries($tee);

    my $lambda       = poly($c, (280.46645e0, 36000.76983e0, 0.0003032e0) );
    my $anomaly      = poly($c, (357.52910e0, 35999.05030e0, -0.0001559e0, -0.00000048e0) );
    my $eccentricity = poly($c, (0.016708617e0, -0.000042037e0, -0.0000001236e0) );
    my $varepsilon   = obliquity($tee);
    my $y = tan-degrees($varepsilon / 2) ** 2;

    my $equation = (1 / (2 * pi))
                 * (  $y * sin-degrees(2 * $lambda)
                    + -2 * $eccentricity * sin-degrees($anomaly)
                    +  4 * $eccentricity * $y * sin-degrees($anomaly) * cos-degrees(2 * $lambda)
                    + -0.5e0 * $y * $y * sin-degrees(4 * $lambda)
                    + -1.25e0 * $eccentricity * $eccentricity * sin-degrees(2 * $anomaly));

    sign($equation) * min(abs($equation), hr(12e0));
}

sub local-from-apparent($tee, $location) {
    $tee - equation-of-time(universal-from-local($tee, $location))
}
sub zone-from-longitude($phi) {
    $phi / 360
}
sub universal-from-local($tee_ell, $location ($latitude, $longitude, $elevation, $zone)) {
    $tee_ell - zone-from-longitude($longitude)
}
sub universal-from-apparent($tee, $location) {
    universal-from-local local-from-apparent($tee, $location), $location
}
sub estimate-prior-solar-longitude($lambda, $tee) {
    my $rate = mean-tropical-year / 360;   # Mean change of one degree.

    my $tau = $tee                              # First approximation.
            - $rate * ((solar-longitude($tee) - $lambda) % 360);

    my $cap-Delta = mod3(solar-longitude($tau) - $lambda,   # Difference in longitude.
                         -180, 180);

    return min($tee, $tau - $rate * $cap-Delta);
}
# technically not needed
sub location($lat, $long, $elev, $zone) { ($lat, $long, $elev, $zone) }

constant j2000 = gregorian-new-year(2000) + hr(12e0);
sub poly($x, @a) {
    return 0 unless @a;
    return @a.first + $x * poly($x, @a.skip(1));
}
sub ephemeris-correction($tee) {
    my $year = gregorian-year-from-fixed(floor($tee));

    my $c = date-difference(
                fixed-from-gregorian((1900, january, 1)),
                fixed-from-gregorian(($year, july, 1))
            ) / 36525;

    my $c2051 = 1/86400
              * (-20 + 32 * ((($year - 1820) / 100) ** 2)
                     + 0.5628e0 * (2150 - $year));

    my $y2000 = $year - 2000;

    my $c2006 = 1/86400
              * poly($y2000, (62.92e0, 0.32217e0, 0.005589e0));

    my $c1987 = 1/86400
              * poly($y2000, (63.86e0, 0.3345e0, -0.060374e0,
                              0.0017275e0,
                              0.000651814e0, 0.00002373599e0));

    my $c1900 = poly($c, (-0.00002e0, 0.000297e0, 0.025184e0,
                          -0.181133e0, 0.553040e0, -0.861938e0,
                          0.677066e0, -0.212591e0));

    my $c1800 = poly($c, (-0.000009e0, 0.003844e0, 0.083563e0,
                          0.865736e0,
                          4.867575e0, 15.845535e0, 31.332267e0,
                          38.291999e0, 28.316289e0, 11.636204e0,
                          2.043794e0));

    my $y1700 = $year - 1700;
    my $c1700 = 1/86400
              * poly($y1700, (8.118780842e0, -0.005092142e0,
                              0.003336121e0, -0.0000266484e0));

    my $y1600 = $year - 1600;
    my $c1600 = 1/86400
              * poly($y1600, (120, -0.9808e0, -0.01532e0,
                              0.000140272128e0));

    my $y1000 = ($year - 1000) / 100e0;
    my $c500  = 1/86400
              * poly($y1000, (1574.2e0, -556.01e0, 71.23472e0, 0.319781e0,
                              -0.8503463e0, -0.005050998e0,
                              0.0083572073e0));

    my $y0 = $year / 100e0;
    my $c0 = 1/86400
           * poly($y0, (10583.6e0, -1014.41e0, 33.78311e0,
                        -5.952053e0, -0.1798452e0, 0.022174192e0,
                        0.0090316521e0));

    my $y1820 = ($year - 1820) / 100e0;
    my $other = 1/86400
              * poly($y1820, (-20, 0, 32));

    if    2051 <= $year <= 2150 { $c2051 }
    elsif 2006 <= $year <= 2050 { $c2006 }
    elsif 1987 <= $year <= 2005 { $c1987 }
    elsif 1900 <= $year <= 1986 { $c1900 }
    elsif 1800 <= $year <= 1899 { $c1800 }
    elsif 1700 <= $year <= 1799 { $c1700 }
    elsif 1600 <= $year <= 1699 { $c1600 }
    elsif  500 <= $year <= 1599 { $c500  }
    elsif -500 <  $year <  500  { $c0    }
    else                        { $other }
}
sub dynamical-from-universal($tee_rom-u) {
    $tee_rom-u + ephemeris-correction($tee_rom-u)
}
sub julian-centuries($tee) {
    (dynamical-from-universal($tee) - j2000) / 36525
}
sub radians-from-degrees($theta) {
    (($theta mod 360) * pi) / 180
}
sub sin-degrees($theta) {
    sin(radians-from-degrees $theta)
}
sub cos-degrees($theta) {
    cos(radians-from-degrees $theta)
}
sub aberration($tee) {
    my $c = julian-centuries($tee);
    return 0.0000974e0
         * cos-degrees(177.63e0 + 35999.01848e0 * $c)
         - 0.005575e0;
}
sub nutation($tee) {
    my $c = julian-centuries($tee);   # moment in Julian centuries

    my $cap-A = poly($c, (124.90e0, -1934.134e0, 0.002063e0));
    my $cap-B = poly($c, (201.11e0, 72001.5377e0, 0.00057e0));

    return -0.004778e0  * sin-degrees($cap-A)
         + -0.0003667e0 * sin-degrees($cap-B);
}
sub solar-longitude($tee) {
    my $c = julian-centuries($tee);   # moment in Julian centuries

    my @coefficients = 403406, 195207, 119433, 112392, 3891, 2819, 1721,
        660, 350, 334, 314, 268, 242, 234, 158, 132, 129, 114,
        99, 93, 86, 78, 72, 68, 64, 46, 38, 37, 32, 29, 28, 27, 27,
        25, 24, 21, 21, 20, 18, 17, 14, 13, 13, 13, 12, 10, 10, 10,
        10;

    my @multipliers = 0.9287892e0, 35999.1376958e0, 35999.4089666e0,
        35998.7287385e0, 71998.20261e0, 71998.4403e0,
        36000.35726e0, 71997.4812e0, 32964.4678e0,
        -19.4410e0, 445267.1117e0, 45036.8840e0, 3.1008e0,
        22518.4434e0, -19.9739e0, 65928.9345e0,
        9038.0293e0, 3034.7684e0, 33718.148e0, 3034.448e0,
        -2280.773e0, 29929.992e0, 31556.493e0, 149.588e0,
        9037.750e0, 107997.405e0, -4444.176e0, 151.771e0,
        67555.316e0, 31556.080e0, -4561.540e0,
        107996.706e0, 1221.655e0, 62894.167e0,
        31437.369e0, 14578.298e0, -31931.757e0,
        34777.243e0, 1221.999e0, 62894.511e0,
        -4442.039e0, 107997.909e0, 119.066e0, 16859.071e0,
        -4.578e0, 26895.292e0, -39.127e0, 12297.536e0,
        90073.778e0;

    my @addends = 270.54861e0, 340.19128e0, 63.91854e0, 331.26220e0,
        317.843e0, 86.631e0, 240.052e0, 310.26e0, 247.23e0,
        260.87e0, 297.82e0, 343.14e0, 166.79e0, 81.53e0,
        3.50e0, 132.75e0, 182.95e0, 162.03e0, 29.8e0,
        266.4e0, 249.2e0, 157.6e0, 257.8e0, 185.1e0, 69.9e0,
        8.0e0, 197.1e0, 250.4e0, 65.3e0, 162.7e0, 341.5e0,
        291.6e0, 98.5e0, 146.7e0, 110.0e0, 5.2e0, 342.6e0,
        230.9e0, 256.1e0, 45.3e0, 242.9e0, 115.2e0, 151.8e0,
        285.3e0, 53.3e0, 126.6e0, 205.7e0, 85.9e0,
        146.1e0;

    my $sigma = [+] (@coefficients Z @addends Z @multipliers).map(
        -> ($x, $y, $z) { $x * sin-degrees($y + $z * $c) }
    );

    my $lambda = 282.7771834e0
               + 36000.76953744e0 * $c
               + 0.000005729577951308232e0 * $sigma;

    return ($lambda + aberration($tee) + nutation($tee)) % 360;
}
# These are in degrees
constant spring = 0;
constant summer = 90;
constant fall   = 180;
constant winter = 270;

sub midday($date,$location) { universal-from-apparent($date + hr(12), $location) }

############################
#    PERSIAN CALENDAR      #
############################
#     §3.1-3 in CC:UE      #
############################
constant persian-epoch = fixed-from-julian((ce(622), 3, 19));
constant tehran = location 35.68, 51.42, 1100, hr(3.5);
sub midday-in-tehran($date) { midday($date, tehran) }
sub persian-new-year-on-or-before($date) {
    my $approx = estimate-prior-solar-longitude(spring, midday-in-tehran $date);
    next
        floor($approx) - 1,
        { solar-longitude(midday-in-tehran $^day) <= spring + 2 }
}
sub fixed-from-persian($p-date ($year, $month, $day)) is export(:persian) {
    my $new-year = persian-new-year-on-or-before( persian-epoch + 180 + floor(mean-tropical-year * (0 < $year ?? ($year - 1) !! $year) ));
    ($new-year - 1) + ($month <= 7 ?? 31 * ($month - 1) !! 30 * ($month - 1) + 6) + $day;
}
sub persian-from-fixed($date) is export(:persian) {
    my $new-year = persian-new-year-on-or-before $date;
    my $y = round(($new-year - persian-epoch) / mean-tropical-year) + 1;
    my $year = 0 < $y ?? $y !! $y - 1; # no year zero
    my $day-of-year = $date - fixed-from-persian(($year, 1, 1)) + 1;
    my $month = $day-of-year <= 186
                    ?? ceiling($day-of-year / 31)
                    !! ceiling( ($day-of-year - 6) / 30);
    my $day = $date - (fixed-from-persian(($year, $month, 1)) - 1);
    ($year, $month, $day);
}

#`<<<
(defun arithmetic-persian-leap-year? (p-year)
  ;; TYPE persian-year -> boolean
  ;; True if $p-year$ is a leap year on the Persian calendar.
  (let* ((y ; Years since start of 2820-year cycles
          (if (< 0 p-year)
              (- p-year 474)
            (- p-year 473))); No year zero
         (year ; Equivalent year in the range 474..3263
          (+ (mod y 2820) 474)))
    (< (mod (* (+ year 38)
               31)
            128)
       31)))

(defun fixed-from-arithmetic-persian (p-date)
  ;; TYPE persian-date -> fixed-date
  ;; Fixed date equivalent to Persian date $p-date$.
  (let* ((day (standard-day p-date))
         (month (standard-month p-date))
         (p-year (standard-year p-date))
         (y ; Years since start of 2820-year cycle
          (if (< 0 p-year)
              (- p-year 474)
            (- p-year 473))); No year zero
         (year ; Equivalent year in the range 474..3263
          (+ (mod y 2820) 474)))
    (+ (1- persian-epoch); Days before epoch
       (* 1029983        ; Days in 2820-year cycles
                                        ; before Persian year 474
          (quotient y 2820))
       (* 365 (1- year)) ; Nonleap days in prior years this
                                        ; 2820-year cycle
       (quotient         ; Leap days in prior years this
                                        ; 2820-year cycle
        (- (* 31 year) 5) 128)
       (if (<= month 7)  ; Days in prior months this year
           (* 31 (1- month))
         (+ (* 30 (1- month)) 6))
       day)))            ; Days so far this month

(defun arithmetic-persian-year-from-fixed (date)
  ;; TYPE fixed-date -> persian-year
  ;; Persian year corresponding to the fixed $date$.
  (let* ((d0      ; Prior days since start of 2820-year cycle
                  ; beginning in Persian year 474
          (- date (fixed-from-arithmetic-persian
                   (persian-date 475 1 1))))
         (n2820   ; Completed prior 2820-year cycles
          (quotient d0 1029983))
         (d1      ; Prior days not in n2820--that is, days
                  ; since start of last 2820-year cycle
          (mod d0 1029983))
         (y2820 ; Years since start of last 2820-year cycle
          (if (= d1 1029982)
              ;; Last day of 2820-year cycle
              2820
            ;; Otherwise use cycle of years formula
            (quotient (+ (* 128 d1) 46878)
                      46751)))
         (year    ; Years since Persian epoch
          (+ 474     ; Years before start of 2820-year cycles
             (* 2820 n2820) ; Years in prior 2820-year cycles
             y2820))); Years since start of last 2820-year
                                        ; cycle
    (if (< 0 year)
        year
      (1- year)))); No year zero

(defun arithmetic-persian-from-fixed (date)
  ;; TYPE fixed-date -> persian-date
  ;; Persian date corresponding to fixed $date$.
  (let* ((year (arithmetic-persian-year-from-fixed date))
         (day-of-year (1+ (- date
                             (fixed-from-arithmetic-persian
                              (persian-date year 1 1)))))
         (month (if (<= day-of-year 186)
                    (ceiling (/ day-of-year 31))
                  (ceiling (/ (- day-of-year 6) 30))))
         (day           ; Calculate the day by subtraction
          (- date (1- (fixed-from-arithmetic-persian
                       (persian-date year month 1))))))
    (persian-date year month day)))
>>>