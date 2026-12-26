// One note, made or replaced whole: it says so at its top. The previous text
// stays in the versions of the note. A note of the person's with the same name
// is left alone.

fn index(note) {
    let english = language() == "en";
    let name = if english { "Tags" } else { "Étiquettes" };
    let mark = if english {
        "This note is written by the “Index of tags” extension: what you add here is replaced."
    } else {
        "Cette note est écrite par l'extension « Index des étiquettes » : ce que vous y ajoutez est remplacé."
    };
    if exists(name) && !read(name).contains(mark) {
        return if english { "You already have a note called “Tags”: it is left as it is." } else { "Vous avez déjà une note « Étiquettes » : elle est laissée telle quelle." };
    }
    let by_tag = #{};
    let paths = notes();
    paths.sort(|a, b| order(a, b));
    for path in paths {
        if path.ends_with(".sheet.md") || path == name + ".md" { continue; }
        for tag in tags(read(path)) {
            if tag in by_tag { by_tag[tag].push(path); } else { by_tag[tag] = [path]; }
        }
    }
    let all = by_tag.keys();
    if all.is_empty() {
        return if english { "No tag in this vault." } else { "Aucune étiquette dans ce coffre." };
    }
    all.sort(|a, b| order(a, b));
    let text = "# " + name + "\n\n> " + mark + "\n";
    for tag in all {
        let list = by_tag[tag];
        text += "\n## " + `${tag} (${list.len()})` + "\n\n";
        for path in list {
            let link = path.sub_string(0, path.len() - 3);
            text += "- [[" + link + "]]\n";
        }
    }
    write(name, text);
    open(name);
    if english { `${all.len()} tag(s).` } else { `${all.len()} étiquette(s).` }
}

// Capitals do not count.
fn order(a, b) {
    let x = a.to_lower();
    let y = b.to_lower();
    if x == y { 0 } else if x < y { -1 } else { 1 }
}

// The tags of a text, once each: `#word`, after a space, outside code.
fn tags(text) {
    let found = [];
    let code = false;
    for line in text.split("\n") {
        line.trim();
        if line.starts_with("```") { code = !code; continue; }
        if code || !line.contains("#") { continue; }
        for word in line.split() {
            if !word.starts_with("#") || word.len() < 2 { continue; }
            let tag = "";
            let letters = 0;
            for c in word.sub_string(1) {
                let n = c.to_int();
                let digit = n >= 48 && n <= 57;
                let letter = (n >= 65 && n <= 90) || (n >= 97 && n <= 122) || n >= 192;
                if !digit && !letter && c != '-' && c != '_' && c != '/' { break; }
                if letter { letters += 1; }
                tag += c;
            }
            // `#12` is a number, `##` a heading.
            if letters > 0 && !found.contains(tag) { found.push(tag); }
        }
    }
    found
}
