import assert from 'node:assert/strict';
import test from 'node:test';

process.env.mode = 'dev';

const { comp_container } = await import('../js-out/app.comp.container.mjs');
const { Op, store, decode_store, read_editor_data } = await import('../js-out/app.schema.mjs');
const { updater } = await import('../js-out/app.updater.mjs');
const { new_reel, toggle_display, record_op, refresh } = await import('../js-out/reel.typed.mjs');
const { make_string } = await import('../js-out/respo.render.html.mjs');
const { with_memo_frame } = await import('../js-out/respo.memo.mjs');
const renderHtml = (reel) => with_memo_frame(() => make_string(comp_container(reel, () => {})));
const clt = await import('../js-out/calcit.core.mjs');
const runtime = await import('../js-out/$runtime.mjs');
const assoc = clt.assoc ?? runtime.$assoc;

// Fixed synthetic archive produced by the clean 0.27.0 tag's native formatter,
// using the pre-upgrade Store layout and format-cirru-edn writer. No user data.
const PRE_031_ARCHIVE = `
%{} 'Store $ :states $ {}
  :cursor $ []
  :data $ {} $ :content "|旧版合成存档🐈"
`;

test('editor data uses empty fallback and preserves valid data', () => {
  const tags = clt.init_tags(['some', 'none', 'content', 'extra']);
  const some = value => clt._PCT__$o__$o_(clt.Option, tags.some, value);
  const none = clt._PCT__$o__$o_(clt.Option, tags.none);
  const content = value => clt.option_$o_unwrap(clt.get(value, tags.content));
  for (const input of [none, some(null), some(undefined), some(false)]) {
    assert.equal(content(read_editor_data(input)), '');
  }
  const original = clt._$n__$M_(tags.content, '中文🐈', tags.extra, 0);
  assert.equal(clt._$n__$e_(read_editor_data(some(original)), original), true);
  for (const input of [true, 0, '']) assert.throws(() => read_editor_data(some(input)));
});

test('renders the typed Reel devtools with an empty history', () => {
  const reel = toggle_display(new_reel(store));
  const html = renderHtml(reel);

  assert.match(html, /placeholder="Content"/);
  assert.match(html, /Merge/);
  assert.match(html, /Reset/);
});

test('content edits survive Reel replay and the existing saved-state format', () => {
  const field = (value, key) => clt.option_$o_unwrap(clt.get(value, clt.init_tags([key])[key]));
  const t = clt.init_tags(['edit-content', 'states', 'data', 'other']);
  const previous = assoc(store, t.states,
    assoc(field(store, 'states'), t.data, clt._$n__$M_(t.other, true)));
  const edit = clt._PCT__$o__$o_(Op, t['edit-content'], clt._$L_(), '中文🐈');
  const reel = record_op(updater, new_reel(previous), edit, 'edit', 1);
  const current = field(reel, 'store');
  assert.equal(field(field(field(current, 'states'), 'data'), 'content'), '中文🐈');
  assert.equal(field(field(field(current, 'states'), 'data'), 'other'), true);
  assert.match(renderHtml(reel), /中文🐈/);
  const restored = clt.option_$o_unwrap(decode_store(clt.parse_cirru_edn(clt.format_cirru_edn(current))));
  assert.equal(clt.format_cirru_edn(restored), clt.format_cirru_edn(current));
  assert.equal(clt.option_$o_unwrap(decode_store(current)), current);
  assert.equal(clt.format_cirru_edn(field(refresh(updater, reel, previous), 'store')), clt.format_cirru_edn(current));
  assert.equal(clt.option_$o_none_$q_(decode_store(clt.parse_cirru_edn('{} (:states $ {} (:cursor |wrong))'))), true);
  assert.equal(clt.option_$o_none_$q_(decode_store(clt.parse_cirru_edn(PRE_031_ARCHIVE.replace(':cursor $ []', ':cursor |wrong')))), true);
  assert.equal(clt.option_$o_some_$q_(decode_store(clt.parse_cirru_edn('{} (:states $ {})'))), true);
  assert.equal(clt.option_$o_some_$q_(decode_store(clt.parse_cirru_edn('{} (:states $ {} (2 ({})) (|panel ({})))'))), true);
  assert.equal(clt.option_$o_none_$q_(decode_store(clt.parse_cirru_edn('{} (:states $ {} (true ({})))'))), true);
});

test('updates and restores an editor with string and number cursor keys', () => {
  const t = clt.init_tags(['edit-content', 'states', 'data', 'content']);
  const edit = clt._PCT__$o__$o_(Op, t['edit-content'], clt._$L_('panel', 2), 'nested');
  const updated = updater(store, edit, 'edit', 1);
  const restored = clt.option_$o_unwrap(decode_store(clt.parse_cirru_edn(clt.format_cirru_edn(updated))));
  const field = (value, key) => clt.option_$o_unwrap(clt.get(value, key));
  const editor = field(field(field(field(restored, t.states), 'panel'), 2), t.data);
  assert.equal(field(editor, t.content), 'nested');
});

test('hydrates the fixed pre-upgrade archive through the typed Reel update path', () => {
  const field = (value, key) => clt.option_$o_unwrap(clt.get(value, clt.init_tags([key])[key]));
  const legacy = clt.parse_cirru_edn(PRE_031_ARCHIVE);
  const stored = clt.option_$o_unwrap(decode_store(legacy));
  const hydrate = clt._PCT__$o__$o_(Op, clt.init_tags(['hydrate-storage'])['hydrate-storage'], stored);
  const reel = record_op(updater, new_reel(store), hydrate, 'legacy-archive', 1);
  const restored = field(reel, 'store');
  const expected = assoc(store, clt.init_tags(['states']).states, field(legacy, 'states'));
  assert.equal(clt._$n__$e_(restored, expected), true);
  assert.equal(field(field(field(restored, 'states'), 'data'), 'content'), '旧版合成存档🐈');
  assert.equal(clt.format_cirru_edn(field(field(restored, 'states'), 'cursor')), clt.format_cirru_edn(clt.parse_cirru_edn('[]')));
  assert.match(renderHtml(reel), /旧版合成存档🐈/);
});
