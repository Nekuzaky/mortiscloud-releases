// ```rebours
// Vacances: 2027-07-10
// Déménagement: 2027-03-01
// ```

fn show(code) {
    let english = language() == "en";
    let now = days(today());
    let rows = [];
    for line in code.split("\n") {
        line.trim();
        if line == "" { continue; }
        let at = line.len() - 10;
        let when = if at > 0 { days(line.sub_string(at)) } else { () };
        if when == () {
            rows.push(#{ left: 9999999, name: line, date: "", said: if english { "a date like 2027-07-10 is missing" } else { "il manque une date comme 2027-07-10" } });
            continue;
        }
        let name = line.sub_string(0, at);
        name.trim();
        if name.ends_with(":") { name.pop(); name.trim(); }
        let left = when - now;
        let said = if left == 0 {
            if english { "**today**" } else { "**aujourd'hui**" }
        } else if left > 0 {
            if english { `**${left}** day(s) left` } else { `encore **${left}** jour(s)` }
        } else {
            if english { `${-left} day(s) ago` } else { `il y a ${-left} jour(s)` }
        };
        rows.push(#{ left: left, name: name, date: line.sub_string(at), said: said });
    }
    if rows.is_empty() {
        return if english { "Write one line for each date: `Holidays: 2027-07-10`" } else { "Une ligne par date : `Vacances: 2027-07-10`" };
    }
    // What comes first is at the top, what is over at the end.
    rows.sort(|a, b| {
        let x = if a.left < 0 { 5000000 - a.left } else { a.left };
        let y = if b.left < 0 { 5000000 - b.left } else { b.left };
        x - y
    });
    let cells = [if english { ["What", "Date", "Time left"] } else { ["Quoi", "Date", "Reste"] }];
    for row in rows { cells.push([row.name, row.date, row.said]); }
    table(cells)
}

// The days since 1970 of `2027-07-10`; nothing when it is not a day.
fn days(text) {
    let parts = text.split("-");
    if parts.len() != 3 || text.len() != 10 { return (); }
    for part in parts {
        for c in part { if c.to_int() < 48 || c.to_int() > 57 { return (); } }
    }
    let y = parse_int(parts[0]);
    let m = parse_int(parts[1]);
    let d = parse_int(parts[2]);
    let leap = (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;
    let long = [31, if leap { 29 } else { 28 }, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if y < 1600 || m < 1 || m > 12 || d < 1 || d > long[m - 1] { return (); }
    let year = if m <= 2 { y - 1 } else { y };
    let month = if m > 2 { m - 3 } else { m + 9 };
    let era = year / 400;
    let of_era = year - era * 400;
    let of_year = (153 * month + 2) / 5 + d - 1;
    era * 146097 + of_era * 365 + of_era / 4 - of_era / 100 + of_year - 719468
}
