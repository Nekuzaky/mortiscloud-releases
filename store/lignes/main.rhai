// Works on the selected lines, and on nothing else.

fn sort_up(note) { change(note, |lines| sorted(lines, 1)) }
fn sort_down(note) { change(note, |lines| sorted(lines, -1)) }

fn once(note) {
    change(note, |lines| {
        let seen = #{};
        let kept = [];
        for line in lines {
            if line != "" && line in seen { continue; }
            if line != "" { seen[line] = true; }
            kept.push(line);
        }
        kept
    })
}

fn number(note) {
    change(note, |lines| {
        let kept = [];
        let n = 0;
        for line in lines {
            if line == "" { kept.push(line); continue; }
            n += 1;
            kept.push(`${n}. ${bare(line)}`);
        }
        kept
    })
}

fn tick(note) {
    change(note, |lines| {
        let kept = [];
        for line in lines {
            let done = line.starts_with("- [ ] ") || line.starts_with("- [x] ");
            kept.push(if line == "" || done { line } else { "- [ ] " + bare(line) });
        }
        kept
    })
}

fn change(note, work) {
    let chosen = note.selection;
    if !chosen.contains("\n") {
        return if language() == "en" { "Select several lines first." } else { "Sélectionnez d'abord plusieurs lignes." };
    }
    let from = note.text.index_of(chosen);
    // The same words twice in the note: which ones is not known.
    if from < 0 || note.text.index_of(chosen, from + 1) >= 0 {
        return if language() == "en" { "This selection is there twice: take a wider one." } else { "Cette sélection existe deux fois : prenez-la plus large." };
    }
    let ends = chosen.ends_with("\n");
    let clean = chosen;
    clean.replace("\r\n", "\n");
    let lines = clean.split("\n");
    if ends { lines.pop(); }
    let made = work.call(lines);
    let text = "";
    for i in 0..made.len() {
        text += made[i];
        if i < made.len() - 1 || ends { text += "\n"; }
    }
    set_note(note.text.sub_string(0, from) + text + note.text.sub_string(from + chosen.len()));
}

fn sorted(lines, way) {
    lines.sort(|a, b| {
        let x = key(a);
        let y = key(b);
        if x == y { 0 } else if x < y { -way } else { way }
    });
    lines
}

// Capitals and accents do not count.
fn key(line) {
    let k = line.to_lower();
    for pair in [["àâä", "a"], ["éèêë", "e"], ["îï", "i"], ["ôö", "o"], ["ùûü", "u"], ["ç", "c"]] {
        for sign in pair[0] { k.replace(sign, pair[1]); }
    }
    k
}

// Without the mark of a list in front.
fn bare(line) {
    for mark in ["- ", "* ", "+ "] {
        if line.starts_with(mark) { return line.sub_string(2); }
    }
    let n = 0;
    while n < line.len() && line[n].to_int() >= 48 && line[n].to_int() <= 57 { n += 1; }
    if n > 0 && line.sub_string(n).starts_with(". ") { return line.sub_string(n + 2); }
    line
}
