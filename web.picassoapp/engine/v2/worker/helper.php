<?php
# © 2026 , Kudryashov Vasili
# Created: 2026-04-25 00:26:28

require_once __DIR__ . '/fmt.php';

function money_fmt_php($val)
{
    return money_fmt($val);
}

/** Translate template key and replace placeholders; never store need_translate in DB. */
function translate_template(string $key, array $replacements = []): string
{
    $text = Translator::t($key);
    if (str_starts_with($text, 'need_translate')) {
        $text = $key;
    }

    foreach ($replacements as $from => $to) {
        $text = str_replace($from, (string)$to, $text);
    }

    return $text;
}

/**
 * Canonical e-Mark / ADAT string for storage.
 * Keeps GS (ASCII 29) and printable ASCII 33–126. HDM rejects a code without GS (error 195).
 */
function normalize_emarks(?string $code): string
{
    if ($code === null) {
        return '';
    }
    $code = trim($code);
    if ($code === '') {
        return '';
    }
    $code = preg_replace('/<GS>/i', "\x1D", $code) ?? $code;
    $code = preg_replace('/\[GS\]/i', "\x1D", $code) ?? $code;
    $code = preg_replace('/\\\\x1[dD]/', "\x1D", $code) ?? $code;
    $code = preg_replace('/\\\\u001[dD]/', "\x1D", $code) ?? $code;
    if ($code !== '' && ord($code[0]) === 232) {
        $code = substr($code, 1);
    }
    $code = preg_replace('/\((\d{2})\)/', '$1', $code) ?? $code;
    $out = '';
    $len = strlen($code);
    for ($i = 0; $i < $len; $i++) {
        $o = ord($code[$i]);
        if ($o === 29 || ($o >= 33 && $o <= 126)) {
            $out .= $code[$i];
        }
    }
    return $out;
}

/** Normalize legacy/auto-generated transfer comments for display. */
function translate_cash_operation_comment(string $comment): string
{
    $comment = trim($comment);
    if ($comment === '') {
        return $comment;
    }

    $patterns = [
        '/^(?:need_translate:?\s*)?Transfer to cashbox (\d+)(.*)$/u' => 'Transfer to cashbox %cashbox',
        '/^(?:need_translate:?\s*)?Transfer from cashbox (\d+)(.*)$/u' => 'Transfer from cashbox %cashbox',
    ];

    foreach ($patterns as $regex => $templateKey) {
        if (!preg_match($regex, $comment, $m)) {
            continue;
        }

        return translate_template($templateKey, ['%cashbox' => $m[1]]) . ($m[2] ?? '');
    }

    if (preg_match('/^Salary payment return\s+(\d{2}\.\d{2}\.\d{4})$/u', $comment, $m)) {
        return translate_template('Salary payment return %date', ['%date' => $m[1]]);
    }
    if (preg_match('/^Salary payment cancel\s+(\d{2}\.\d{2}\.\d{4})\s*:?\s*(.+)$/u', $comment, $m)) {
        return translate_template('Salary payment cancel %date: %staff', [
            '%date' => $m[1],
            '%staff' => $m[2],
        ]);
    }
    if (preg_match('/^Salary payment\s+(\d{2}\.\d{2}\.\d{4})$/u', $comment, $m)) {
        return translate_template('Salary payment %date', ['%date' => $m[1]]);
    }

    // Salary: English key, or legacy rows saved with broken "????" translations.
    if (preg_match('/^Salary payment\s+(\d{2}\.\d{2}\.\d{4})\s*:?\s*(.+)$/u', $comment, $m)
        || preg_match('/^\?+(?:\s+\?+)?\s+(\d{2}\.\d{2}\.\d{4})\s*:?\s*(.+)$/u', $comment, $m)) {
        return translate_template('Salary payment %date: %staff', [
            '%date' => $m[1],
            '%staff' => $m[2],
        ]);
    }

    return $comment;
}
