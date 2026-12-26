// ```emprunt
// montant: 180000
// taux: 3,4
// années: 20
// ```
// Simple arithmetic at a constant rate: neither insurance nor fees.

fn show(code) {
    let english = language() == "en";
    let amount = value(code, ["montant", "amount"]);
    let rate = value(code, ["taux", "rate"]);
    let years = value(code, ["années", "annees", "durée", "years"]);
    if amount == () || rate == () || years == () || amount <= 0.0 || rate < 0.0 || rate > 100.0 || years <= 0.0 || years > 60.0 {
        return if english {
            "Three lines: `amount: 180000`, `rate: 3.4`, `years: 20`"
        } else {
            "Trois lignes : `montant: 180000`, `taux: 3,4`, `années: 20`"
        };
    }
    let months = (years * 12.0).round().to_int();
    if months < 1 { months = 1; }
    let monthly = rate / 1200.0;
    let pay = if monthly == 0.0 {
        amount / months
    } else {
        amount * monthly / (1.0 - (1.0 + monthly) ** (0 - months).to_float())
    };
    let head = [
        [if english { "Monthly payment" } else { "Mensualité" }, if english { "Months" } else { "Mois" }, if english { "Interest in all" } else { "Intérêts en tout" }, if english { "Paid in all" } else { "Payé en tout" }],
        [`**${money(pay)}**`, months, money(pay * months - amount), money(pay * months)]
    ];
    let rows = [if english { ["Year", "Interest", "Paid back", "Still owed"] } else { ["Année", "Intérêts", "Remboursé", "Reste dû"] }];
    let left = amount;
    let year = 1;
    let done = 0;
    while done < months {
        let interest = 0.0;
        let back = 0.0;
        let n = 0;
        while n < 12 && done < months {
            let i = left * monthly;
            interest += i;
            back += pay - i;
            left -= pay - i;
            n += 1;
            done += 1;
        }
        if left < 0.005 { left = 0.0; }
        rows.push([year, money(interest), money(back), money(left)]);
        year += 1;
    }
    table(head) + "\n" + table(rows)
}

fn value(code, names) {
    for line in code.split("\n") {
        let parts = line.split(":");
        if parts.len() != 2 { continue; }
        let name = parts[0].to_lower();
        name.trim();
        if !names.contains(name) { continue; }
        let number = "";
        for c in parts[1] {
            if c == ',' || c == '.' { number += "."; }
            else if c.to_int() >= 48 && c.to_int() <= 57 { number += c; }
            else if c == '-' { return (); }
        }
        try { return parse_float(number); } catch { return (); }
    }
    ()
}

// 1234567.891 as 1 234 567,89 or 1,234,567.89.
fn money(x) {
    let english = language() == "en";
    let cents = (x * 100.0).round().to_int();
    let sign = if cents < 0 { "-" } else { "" };
    if cents < 0 { cents = -cents; }
    let whole = (cents / 100).to_string();
    let part = (cents % 100).to_string();
    if part.len() < 2 { part = "0" + part; }
    let out = "";
    let n = 0;
    for i in 0..whole.len() {
        if i > 0 && (whole.len() - i) % 3 == 0 { out += if english { "," } else { " " }; }
        out += whole[i];
    }
    sign + out + (if english { "." } else { "," }) + part
}
