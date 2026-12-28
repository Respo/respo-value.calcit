import assert from 'node:assert/strict';
import test from 'node:test';
import * as clt from '../js-out/calcit.core.mjs';
import { $callMethod } from '../js-out/$runtime.mjs';
import {
  comp_value,
  comp_inspected_value,
  use_value_inspector,
  use_value_inspector_at,
  comp_list,
  comp_vector,
  comp_set,
  comp_map,
  render_fields,
  read_cursor,
  read_folded,
  read_state_data,
} from '../js-out/respo-value.comp.value.mjs';
import { comp_container, read_states } from '../js-out/respo-value.comp.container.mjs';
import { make_states_op } from '../js-out/respo-value.schema.mjs';
import { updater } from '../js-out/respo-value.updater.mjs';
import { _$gt$gt, data_states } from '../js-out/respo.core.mjs';
import { bind_states_op } from '../js-out/respo.hooks.mjs';
import { make_string } from '../js-out/respo.render.html.mjs';
import { with_memo_frame, component_cache_size, reset_component_caches_$x_ } from '../js-out/respo.memo.mjs';

const t = clt.init_tags(['cursor', 'data', 'states', 'value', 'folded?', 'event', 'click', 'example']);
const map = clt._$n__$M_;
const list = clt._$L_;
const states = map(t.cursor, list('sample'));

test('state boundary reads only states, not unrelated heterogeneous demo values', () => {
  const result = read_states(map(t.states, states, t.value, list(1, 2)));
  assert.equal(clt.count(read_cursor(result)), 1);
  assert.equal(clt.count(read_states(map())), 0);
  assert.throws(() => read_states(map(t.states, 123)), /expected map/);
});

test('cursor is validated as a list, rejecting missing or malformed values', () => {
  assert.equal(clt.count(read_cursor(states)), 1);
  assert.throws(() => read_cursor(map()), /unwrap/);
  assert.throws(() => read_cursor(map(t.cursor, 123)), /expected list/);
});

test('folded state preserves false, null defaults and checked boolean shape', () => {
  assert.equal(read_folded(map(), true), true);
  assert.equal(read_folded(map(t['folded?'], false), true), false);
  assert.equal(read_folded(map(t['folded?'], null), true), true);
  assert.throws(() => read_folded(map(t['folded?'], 'false'), true), /expected bool/);
});

test('state payload permits missing or null data, but rejects non-map data', () => {
  assert.equal(clt.count(read_state_data(map())), 0);
  assert.equal(clt.count(read_state_data(map(t.data, null))), 0);
  assert.throws(() => read_state_data(map(t.data, 123)), /expected map/);
});

test('primitive and nested collection values render through the public API', () => {
  for (const [value, expected] of [[null, /nil/], [123, /123/], ['sample', /sample/], [false, /false/], [list(1, list(2, 3)), /\[\]/], [map(t.example, list(1, 2)), /example/]]) {
    assert.match(with_memo_frame(() => make_string(comp_value(states, value, 2, make_states_op))), expected);
  }
});

test('typed demo entries render every original label without changing their order', () => {
  const html = with_memo_frame(() => make_string(comp_container(map(t.states, map()))));
  const labels = ['a nil:', 'a number:', 'a string:', 'a tag:', 'a bool:',
    'a function:', 'a list:', 'a vector:', 'a hash-set:', 'a nested vector:',
    'a hash-map:', 'a nested hash-map:', 'a mixed data:', 'an element'];
  let previous = -1;
  for (const label of labels) {
    const index = html.indexOf(label);
    assert.ok(index > previous, `missing or reordered demo label: ${label}`);
    previous = index;
  }
});

test('all collection expanders dispatch a single states Enum in both directions', () => {
  const set = new Set([1, 2]);
  for (const [component, value] of [[comp_list, list(1, 2)], [comp_vector, list(1, 2)], [comp_set, set], [comp_map, map(t.example, 1)]]) {
    for (const folded of [false, true]) {
      const input = map(t.cursor, list('sample'), t.data, map(t['folded?'], folded));
      const element = with_memo_frame(() => component(input, value, 1, make_states_op));
      const events = element.event;
      const click = clt.option_$o_unwrap(clt.get(events, t.click));
      let captured;
      click(null, (...args) => { assert.equal(args.length, 1); captured = args[0]; });
      assert.equal(captured.tag, 'states');
      const data = captured.fields[1];
      assert.equal(read_folded(data, folded), !folded);
    }
  }
});

test('heterogeneous fields keep raw cursor keys, folding and DOM identity across inserts and removals', () => {
  reset_component_caches_$x_();
  const tags = clt.init_tags(['children', 'node', 'key', 'false']);
  const listKey = list(1, 2);
  const firstFunction = value => value;
  const secondFunction = value => value;
  const keys = [false, listKey, 0, '', 'false', tags.false, firstFunction, secondFunction];
  const inputStates = map(t.cursor, list('sample'),
    false, map(t.data, map(t['folded?'], true)),
    listKey, map(t.data, map(t['folded?'], false)));
  const elementOf = pair => {
    const node = clt.option_$o_unwrap(pair.node);
    assert.equal(node.tag, 'element');
    return node.fields[0];
  };
  const inspect = visibleKeys => with_memo_frame(() => {
    const data = map(...visibleKeys.flatMap(key => [key, list(42)]));
    const tree = render_fields(inputStates, data, 2, make_states_op);
    assert.doesNotThrow(() => make_string(tree));
    return clt.listToArray(tree.children).map(pair => {
      const row = elementOf(pair);
      const valuePair = clt.listToArray(row.children).find(child => child.key === 2);
      const valueNode = elementOf(valuePair);
      const click = clt.option_$o_unwrap(clt.get(valueNode.event, t.click));
      let operation;
      click(null, (...args) => { assert.equal(args.length, 1); operation = args[0]; });
      const cursor = clt.listToArray(operation.fields[0]);
      assert.equal(cursor[0], 'sample');
      assert.equal(cursor.length, 2);
      return {rawKey: cursor[1], domKey: pair.key,
        toggledFolded: read_folded(operation.fields[1], false)};
    });
  });
  const initial = inspect(keys);
  assert.equal(new Set(initial.map(row => row.domKey)).size, keys.length);
  assert.ok(initial.every(row => typeof row.domKey === 'string'));
  assert.equal(initial.find(row => row.rawKey === false).toggledFolded, false);
  assert.equal(initial.find(row => clt._$e_(row.rawKey, listKey)).toggledFolded, true);
  const inserted = inspect(['added', ...keys.slice().reverse()]);
  for (const oldRow of initial) {
    assert.equal(inserted.find(row => clt._$e_(row.rawKey, oldRow.rawKey)).domKey, oldRow.domKey);
  }
  const remaining = inspect(keys.filter(key => key !== false));
  for (const row of remaining) {
    assert.equal(row.domKey, initial.find(oldRow => clt._$e_(row.rawKey, oldRow.rawKey)).domKey);
  }
  assert.equal(component_cache_size(), keys.length - 1);
  with_memo_frame(() => {});
  assert.equal(component_cache_size(), 0);
  assert.throws(() => inspect([null]), /expected-non-nil-data-key/);
  reset_component_caches_$x_();
});

test('custom downstream states-op builder receives cursor and toggled state', () => {
  const input = map(t.cursor, list('custom', 0), t.data, map(t['folded?'], false));
  const customBuilder = (cursor, nextState) => ({ kind: 'downstream-states', cursor, nextState });
  const element = with_memo_frame(() => comp_value(input, list(1, 2), 1, customBuilder));
  const click = clt.option_$o_unwrap(clt.get(element.event, t.click));
  let captured;
  click(null, op => { captured = op; });
  assert.equal(captured.kind, 'downstream-states');
  assert.deepEqual(clt.listToArray(captured.cursor), ['custom', 0]);
  assert.equal(read_folded(captured.nextState, false), true);
});

test('nominal Struct (Element) and Enum values render with type/variant identity and fold toggling (#55)', () => {
  const demoHtml = with_memo_frame(() => make_string(comp_container(map(t.states, map()))));
  assert.doesNotMatch(demoHtml, /\bunknown\b/);
  assert.match(demoHtml, /Element\{\}/);

  const someTags = clt.init_tags(['some', 'none']);
  const someVal = clt._PCT__$o__$o_(clt.Option, someTags.some, 42);
  const noneVal = clt._PCT__$o__$o_(clt.Option, someTags.none);

  const someExpanded = with_memo_frame(() => make_string(comp_value(states, someVal, 2, make_states_op)));
  assert.match(someExpanded, /Option :some/);
  assert.match(someExpanded, /42/);

  const someFolded = with_memo_frame(() => make_string(comp_value(states, someVal, 0, make_states_op)));
  assert.match(someFolded, /Option :some~1/);

  const noneHtml = with_memo_frame(() => make_string(comp_value(states, noneVal, 2, make_states_op)));
  assert.match(noneHtml, /Option :none/);

  // Verify fold toggling on nominal Enum with payload
  const enumEl = with_memo_frame(() => comp_value(map(t.cursor, list('sample'), t.data, map(t['folded?'], false)), someVal, 1, make_states_op));
  const enumClick = clt.option_$o_unwrap(clt.get(enumEl.event, t.click));
  let enumOp;
  enumClick(null, op => { enumOp = op; });
  assert.equal(enumOp.tag, 'states');
  assert.equal(read_folded(enumOp.fields[1], false), true);

  // Verify fold toggling on nominal Struct (Element)
  const elem = with_memo_frame(() => comp_value(states, 1, 1, make_states_op));
  const structEl = with_memo_frame(() => comp_value(map(t.cursor, list('sample'), t.data, map(t['folded?'], false)), elem, 1, make_states_op));
  const structHtml = with_memo_frame(() => make_string(structEl));
  assert.match(structHtml, /Element\{\}/);
  const structClick = clt.option_$o_unwrap(clt.get(structEl.event, t.click));
  let structOp;
  structClick(null, op => { structOp = op; });
  assert.equal(structOp.tag, 'states');
  assert.equal(read_folded(structOp.fields[1], false), true);
});

test('comp-inspected-value and ValueInspectorPlugin derive states-op polymorphically from bound states', () => {
  const rootBound = bind_states_op(map(t.cursor, list('poly')), make_states_op);
  const boundStates = data_states(rootBound, false);

  // 3-arg comp-inspected-value renders and dispatches without manual state-op argument
  const el = with_memo_frame(() => comp_inspected_value(boundStates, list(10, 20), 1));
  assert.match(with_memo_frame(() => make_string(el)), /10/);
  const click = clt.option_$o_unwrap(clt.get(el.event, t.click));
  let captured;
  click(null, op => { captured = op; });
  assert.equal(captured.tag, 'states');
  assert.deepEqual(clt.listToArray(captured.fields[0]), ['poly', false]);
  assert.equal(read_folded(captured.fields[1], false), true);

  // ValueInspectorPlugin hook (.ui, .with-level, .level, .folded?, .toggle!, use-value-inspector-at)
  let store = map(t.states, map());
  const d = op => { store = updater(store, op); };
  const branchStates = () => _$gt$gt(bind_states_op(read_states(store), make_states_op), 'inspector');

  const plugin0 = use_value_inspector(branchStates(), list(10, 20));
  assert.equal($callMethod(plugin0, 'level'), 0);
  assert.equal($callMethod(plugin0, 'folded?'), true);
  assert.match(with_memo_frame(() => make_string($callMethod(plugin0, 'ui'))), /\[\]~2/);

  const plugin1 = $callMethod(plugin0, 'with-level', 1);
  assert.equal($callMethod(plugin1, 'level'), 1);
  assert.equal($callMethod(plugin1, 'folded?'), false);
  assert.match(with_memo_frame(() => make_string($callMethod(plugin1, 'ui'))), /20/);

  const pluginAt = use_value_inspector_at(branchStates(), map(t.example, list(7, 8)), 2);
  assert.match(with_memo_frame(() => make_string($callMethod(pluginAt, 'ui'))), /example/);

  $callMethod(plugin0, 'toggle!', d);
  const pluginAfter = use_value_inspector(branchStates(), list(10, 20));
  assert.equal($callMethod(pluginAfter, 'folded?'), false);
  assert.match(with_memo_frame(() => make_string($callMethod(pluginAfter, 'ui'))), /10/);
});
