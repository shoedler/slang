/**
 * @file Token-only tree-sitter grammar for slang (Zed needs a tree-sitter grammar for highlighting).
 *
 * This is deliberately NOT a parser: it only splits a file into words, strings, numbers, comments and
 * operators, and nests brackets (for bracket matching and indentation). Like the TextMate and vim syntaxes,
 * the only thing to keep in sync with the language is the keyword list (see `keywords` in scanner.c).
 */

/// <reference types="tree-sitter-cli/dsl" />
// @ts-check

const KEYWORDS = [
  'and', 'base', 'break', 'catch', 'cls', 'const', 'ctor', 'else', 'false', 'fn', 'for', 'from', 'if',
  'import', 'in', 'is', 'let', 'nil', 'not', 'or', 'print', 'ret', 'skip', 'static', 'this', 'throw',
  'true', 'try', 'while',
];

const OPERATORS = [
  '...', '..', '->', '++', '--', '+=', '-=', '*=', '/=', '%=', '==', '!=', '<=', '>=',
  '=', '<', '>', '+', '-', '*', '/', '%', '!', '?', ':',
];

module.exports = grammar({
  name: 'slangscript',

  extras: $ => [/\s/, $.comment],

  word: $ => $.identifier,

  rules: {
    source_file: $ => repeat($._item),

    _item: $ =>
      choice(
        $.paren_group,
        $.bracket_group,
        $.brace_group,
        $.function_name,
        $.class_name,
        ...KEYWORDS,
        ...OPERATORS,
        ',',
        '.',
        ';',
        $.identifier,
        $.number,
        $.string,
      ),

    paren_group: $ => seq('(', repeat($._item), ')'),
    bracket_group: $ => seq('[', repeat($._item), ']'),
    brace_group: $ => seq('{', repeat($._item), '}'),

    // `fn name` / `cls Name` - word pairs, only so the outline has something to show.
    // An anonymous fn is followed by `(`, `->` or `{`, so it stays a plain `fn` keyword.
    function_name: $ => prec(1, seq('fn', field('name', $.identifier))),
    class_name: $ => prec(1, seq('cls', field('name', $.identifier))),

    string: $ =>
      seq('"', repeat(choice(alias(token.immediate(prec(1, /[^"\\]+/)), $.string_content), $.escape_sequence)), '"'),

    escape_sequence: _ => token.immediate(seq('\\', /[frntvb\\"'0]/)),

    number: _ => token(choice(/0[xX][0-9a-fA-F]+/, /0[bB][01]+/, /0[oO][0-7]+/, /[0-9]+(\.[0-9]+)?/)),

    identifier: _ => /[a-zA-Z_][a-zA-Z0-9_]*/,

    comment: _ => token(seq('//', /[^\n]*/)),
  },
});
