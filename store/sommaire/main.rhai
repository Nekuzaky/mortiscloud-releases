// The contents of a note, as links to its headings, in a quote of their own under
// the title. Only that quote is ever changed: it starts with `> [!sommaire]`.

const OPEN = "> [!sommaire]";

fn write_it(note) {
    let text = plain(note.text);
    let rows = headings(text);
    if rows.is_empty() {
        return if language() == "en" { "This note has no heading." } else { "Cette note n'a aucun titre." };
    }
    let list = global::OPEN + (if language() == "en" { " Contents" } else { " Sommaire" });
    let least = 6;
    for row in rows { if row.level < least { least = row.level; } }
    let counts = [0, 0, 0, 0, 0, 0];
    for row in rows {
        let depth = row.level - least;
        // A level that was skipped counts as one.
        for i in 0..depth { if counts[i] == 0 { counts[i] = 1; } }
        counts[depth] += 1;
        for i in (depth + 1)..6 { counts[i] = 0; }
        let number = "";
        for i in 0..=depth { number += `${counts[i]}.`; }
        list += "\n> " + number + " [[#" + row.title + "]]";
    }
    set_note(as_it_was(put(text, list), note));
    if language() == "en" { `${rows.len()} heading(s).` } else { `${rows.len()} titre(s).` }
}

fn take_away(note) {
    let text = plain(note.text);
    let place = between(text);
    if place.from < 0 {
        return if language() == "en" { "No contents here." } else { "Pas de sommaire ici." };
    }
    let rest = text.sub_string(place.to);
    while rest.starts_with("\n") { rest = rest.sub_string(1); }
    set_note(as_it_was(text.sub_string(0, place.from) + rest, note));
}

fn plain(text) {
    text.replace("\r\n", "\n");
    text
}

// With the ends of line the note had.
fn as_it_was(text, note) {
    if note.text.contains("\r\n") { text.replace("\n", "\r\n"); }
    text
}

// Where the contents already are, to the end of their quote; -1 when they are not.
fn between(text) {
    let from = if text.starts_with(global::OPEN) { 0 } else { text.index_of("\n" + global::OPEN) + 1 };
    if from == 0 && !text.starts_with(global::OPEN) { return #{ from: -1, to: -1 }; }
    let to = from;
    loop {
        let end = text.index_of("\n", to);
        if end < 0 { to = text.len(); break; }
        if end + 1 >= text.len() || text[end + 1] != '>' { to = end; break; }
        to = end + 1;
    }
    #{ from: from, to: to }
}

// The headings below the first title, without those in code.
fn headings(text) {
    let rows = [];
    let code = false;
    let first = true;
    for line in text.split("\n") {
        let start = line;
        start.trim();
        if start.starts_with("```") || start.starts_with("~~~") { code = !code; }
        if code || !line.starts_with("#") { continue; }
        let level = 0;
        while level < line.len() && line[level] == '#' { level += 1; }
        if level > 6 || level == line.len() || line[level] != ' ' { continue; }
        let title = line.sub_string(level);
        title.trim();
        // The title of the note itself is not part of its contents.
        let whole = first && level == 1;
        first = false;
        if whole || title == "" || title.contains("[[") || title.contains("]]") { continue; }
        rows.push(#{ level: level, title: title });
    }
    rows
}

fn put(text, list) {
    let place = between(text);
    if place.from >= 0 {
        return text.sub_string(0, place.from) + list + text.sub_string(place.to);
    }
    // Under the first title, or else after the header, or at the top.
    let lines = text.split("\n");
    let at = 0;
    if lines[0] == "---" {
        let n = 1;
        while n < lines.len() && lines[n] != "---" { n += 1; }
        if n < lines.len() { at = n + 1; }
    }
    let n = at;
    while n < lines.len() && lines[n] == "" { n += 1; }
    if n < lines.len() && lines[n].starts_with("# ") { at = n + 1; }
    let before = "";
    for i in 0..at { before += lines[i] + "\n"; }
    let after = "";
    for i in at..lines.len() {
        after += lines[i];
        if i < lines.len() - 1 { after += "\n"; }
    }
    let gap = if at > 0 { "\n" } else { "" };
    let end = if after.starts_with("\n") { "\n" } else { "\n\n" };
    before + gap + list + end + after
}
