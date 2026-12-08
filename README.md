# Date::Calendars

A module enabling support for a wide range of non-Gregorian calendars in `Date` objects.

This module adds three new properties/methods to `Date`:

| attribute | type  | description                     |
|:---------:|:-------:|---------------------------------|
| calendar  |  `Str`  | the calendar system used|
|    era    |  `Int`  | the era of a calendar (generally 0 or 1) |
|   cycle   |  `Int`  | the cycle (for lunisolar systems) |
| days-in-week  |  `Int`  | the number of days in this date's week |

The `days-in-week` attribute currently always returns `7`, however, future calendar additions will return different values when appropriate.

Currently supported values for `calendar` are the following:

| calendar | description |
| :--: |---|
| gregorian | The standard Gregorian calendar (identical in functionality to `CORE::Date` |
| julian | The Julian calendar, the predecessor to the Gregorian calendar and still used in some Christian churchesa|
| coptic | The Coptic calendar, used primarily in the Coptic Orthodox and Catholic churches |
| ethiopic | The Ge'ez calendar, officially used in Ethiopia, as well as by a number of Christian churches |
| hebrew | The Jewish calendar, used for liturgical purposes throughout the Jewish world |
| islamic-tabular | The Islamic calendar, as defined by numerical calculations (rather than observations). |
| persian | The Persian calendar, as used officially in Iran and parts of Afghanistan. This is an algorithmic version that is virtually never out of sync with observational patterns. |


### Project Goal

Ultimately, this project will, similar to `DateTime::Timezones`, aim to produce a drop-in replacement for the core `Date` and `DateTime` classes.  Currently support is limited to `Date` only, with no guarantee provided for interactions between `Date` and `DateTime`.

### ⚠ Experimental ⚠
The design of modules may vary as the project progresses. In particular, the algorithms sub modules may eventually be pulled out into a different project: do not rely on their present structure. Module organization and API will be locked at v1.0.

## Algorithms
This module implements the algorithms contained in *Calendrical Calculations: The Ultimate Edition* by Edward M. Reingold and Nachum Dershowitz.
They have been kind enough to grant permission and per their request, this code is being released under the Apache license.
This license is largely similar in permission to the Artistic License, and so should not cause problems for virtually any Raku projects.

## Progress
The goal is to complete the following calendars first, as they are covered in CLDR and thus key for enabling full 
functionality in `Intl::Date::Format`.  

 - [ ] Buddhist
 - [ ] Chinese
 - [x] Coptic
 - [ ] Dangi
 - [x] Ethiopic
 - [ ] Ethiopic Amete-Alam
 - [x] Gregorian
 - [x] Hebrew
 - [ ] Indian
 - [ ] Islamic (Astronomical)
 - [ ] Islamic (Saudi Arabia)
 - [x] Islamic (Tabular/Civil)
 - [ ] Islamic (Umm al-Qura)
 - [ ] Japanese
 - [x] Persian
 - [ ] Republic of China

From there, additional calendars will be added:
 - [ ] Armenian
 - [ ] Babylonian
 - [ ] Bahá'i
 - [ ] Egyptian
 - [ ] French Revolutionary
 - [ ] Hindu (historical)
 - [ ] Icelandic
 - [x] Julian 
 - [ ] Samaritan
 - [ ] Tibetan
 - [ ] Vietnamese 

Eventually, the following will be added, however, they will require architectural modifications as they don't fit
nicely into the year/month/day system that `Dateish` assumes.
 - [ ] Akan calendar
 - [ ] Aztec calendars
 - [ ] Balinese Pawukon
 - [ ] ISO
 - [ ] Mayan calendars

Support is available for user-defined calendars.  Other projects may create provide unit class modules called `Date::Calendars::FooBarDate`, where `FooBar` is the name of the calendar system.  It is then usable via `Date.new(..., :calendar<foo-bar>)`.  See the submodules as examples.

## License and Copyright
The Raku code is Copyright 2026 by Matthew Stuckwisch. This module is licensed under the Apache License 2.0.

## Version history

 * **v0.1.0**
   * Initial release