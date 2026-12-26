// Words of the selection, or of the whole note without its header and its code.

fn count(note) {
    let chosen = note.selection;
    chosen.trim();
    let text = if chosen == "" { body(note.text) } else { chosen };
    let words = 0;
    let signs = 0;
    for word in text.split() {
        let letters = 0;
        for c in word {
            let n = c.to_int();
            if (n >= 48 && n <= 57) || (n >= 65 && n <= 90) || (n >= 97 && n <= 122) || n >= 192 { letters += 1; }
        }
        if letters > 0 { words += 1; }
        signs += word.len();
    }
    // 230 words a minute to read, 140 to say.
    let read = spell(words * 60 / 230);
    let say = spell(words * 60 / 140);
    if language() == "en" {
        `${words} words, ${signs} characters. ${read} to read, ${say} to say aloud.`
    } else {
        `${words} mots, ${signs} signes. ${read} à lire, ${say} à dire à voix haute.`
    }
}

fn body(text) {
    let out = "";
    let code = false;
    let header = false;
    let n = 0;
    for line in text.split("\n") {
        line.trim();
        n += 1;
        if n == 1 && line == "---" { header = true; continue; }
        if header { if line == "---" { header = false; } continue; }
        if line.starts_with("```") { code = !code; continue; }
        if !code { out += line + "\n"; }
    }
    out
}

fn spell(seconds) {
    if seconds < 60 { return `${seconds} s`; }
    let minutes = (seconds + 30) / 60;
    if minutes < 60 { `${minutes} min` } else { `${minutes / 60} h ${minutes % 60} min` }
}
