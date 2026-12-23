import subprocess, os, re

root = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
diffdir = os.path.join(root, '03-writeup', 'Manuscript_diff')
oldsrc = os.path.join(root, '03-writeup', 'Manuscript_old', 'Deshmukh_2026_Classifier_Disagreement_old.tex')
src = os.path.join(root, '03-writeup', '202612_Revision', 'main.tex')
tmpdir = os.path.join(os.environ['TEMP'], 'opencode')
os.makedirs(tmpdir, exist_ok=True)


def find_group_end(s, start):
    # start points at '{'
    depth = 0
    k = start
    while k < len(s):
        c = s[k]
        if c == '\\':
            k += 2
            continue
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth == 0:
                return k + 1
        k += 1
    raise ValueError('unbalanced group')


def unwrap_groups(s, marker):
    out = []
    i = 0
    while True:
        j = s.find(marker, i)
        if j < 0:
            out.append(s[i:])
            break
        out.append(s[i:j])
        open_brace = j + len(marker) - 1
        e = find_group_end(s, open_brace)
        out.append(s[open_brace + 1:e - 1])
        i = e
    return ''.join(out)


def convert_tabular_specs(s):
    out = []
    i = 0
    pat = re.compile(r'\\begin\{tabular\*?\}')
    while True:
        m = pat.search(s, i)
        if not m:
            out.append(s[i:])
            break
        out.append(s[i:m.end()])
        pos = m.end()
        ws = pos
        while pos < len(s) and s[pos].isspace():
            pos += 1
        out.append(s[ws:pos])
        if m.group(0) == '\\begin{tabular*}':
            if pos < len(s) and s[pos] == '{':
                e = find_group_end(s, pos)
                out.append(s[pos:e])
                pos = e
                ws = pos
                while pos < len(s) and s[pos].isspace():
                    pos += 1
                out.append(s[ws:pos])
        if pos < len(s) and s[pos] == '{':
            e = find_group_end(s, pos)
            spec = s[pos:e]
            out.append(re.sub(r'd\{[^{}]*\}', 'c', spec))
            i = e
        else:
            i = pos
    return ''.join(out)


def preprocess(path, outpath):
    t = open(path, encoding='utf-8').read()
    t = unwrap_groups(t, r'\textcolor{blue}{')
    t = unwrap_groups(t, r'\mathcolor{blue}{')
    t, m = re.subn(r'\\textsuperscript\{([^{}]*)\}', r'$^{\1}$', t)
    t = t.replace(r'\mathord{<}', r'\textless{}')
    t = convert_tabular_specs(t)
    open(outpath, 'w', encoding='utf-8', newline='').write(t)
    return m


def clean_specs(text):
    out = []
    i = 0
    pat = re.compile(r'\\begin\{tabular\*?\}')
    while True:
        m = pat.search(text, i)
        if not m:
            out.append(text[i:])
            break
        out.append(text[i:m.end()])
        pos = m.end()
        ws = pos
        while pos < len(text) and text[pos].isspace():
            pos += 1
        out.append(text[ws:pos])
        if m.group(0) == '\\begin{tabular*}':
            if pos < len(text) and text[pos] == '{':
                e = find_group_end(text, pos)
                out.append(text[pos:e])
                pos = e
                ws = pos
                while pos < len(text) and text[pos].isspace():
                    pos += 1
                out.append(text[ws:pos])
        if pos < len(text) and text[pos] == '{':
            e = find_group_end(text, pos)
            spec = text[pos:e]
            spec = re.sub(r'\\DIF(?:add|del)(?:FL)?\{([^{}]*)\}', r'\1', spec)
            spec = re.sub(r'\\DIF(?:add|del)(?:begin|end)FL\b\s*', '', spec)
            out.append(spec)
            i = e
        else:
            i = pos
    return ''.join(out)


def main():
    tmpold = os.path.join(tmpdir, 'old_diff_input.tex')
    tmpnew = os.path.join(tmpdir, 'main_diff_input.tex')
    print('old sup:', preprocess(oldsrc, tmpold))
    print('new sup:', preprocess(src, tmpnew))
    out = os.path.join(diffdir, 'Manuscript_diff.tex')
    with open(out, 'wb') as f:
        p = subprocess.run(
            ['latexdiff', '--graphics-markup=new-only', tmpold, tmpnew],
            cwd=diffdir, stdout=f, stderr=subprocess.DEVNULL)
    print('latexdiff exit', p.returncode)
    d = open(out, encoding='utf-8').read()
    d = d.replace(tmpold, r'..\Manuscript_old\Deshmukh_2026_Classifier_Disagreement_old.tex')
    d = d.replace(tmpnew, r'..\202612_Revision\main.tex')

    def clean_table(m):
        return re.sub(
            r'\\(?:DIFaddbeginFL|DIFaddendFL|DIFdelbeginFL|DIFdelendFL)\b\s*',
            '', m.group(0))

    d = re.sub(r'\\begin\{(?:table|sidewaystable)\}.*?\\end\{(?:table|sidewaystable)\}', clean_table, d, flags=re.S)
    # keep \cmidrule arguments intact (latexdiff wraps them in DIF macros)
    d = '\n'.join(
        re.sub(r'\\DIF(?:add|del)(?:FL)?\{([^{}]*)\}', r'\1', line)
        if '\\cmidrule' in line else line
        for line in d.split('\n'))
    d = clean_specs(d)
    open(out, 'w', encoding='utf-8', newline='').write(d)
    print('generated', len(d))


if __name__ == '__main__':
    main()
