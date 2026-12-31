
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |respo-value
  :entries $ {} $ :default
    {} (:init-fn 'respo-value.main/main!) (:reload-fn 'respo-value.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'respo-value.schema/Op
  :files $ {}
    'respo-value.comp.container $ %{} 'FileEntry
      :defs $ {}
        'DemoEntry $ %{} 'CodeEntry
          :code $ quote $ defstruct DemoEntry (:label String)
            :value $ Option DemoValue
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |preserves-label-and-falsy-payloads)
            :code $ quote $ let
                nil-entry $ DemoEntry :label |nil :value None
                false-entry $ DemoEntry :label |false :value $ Some false
                zero-entry $ DemoEntry :label |zero :value $ Some 0
                empty-entry $ DemoEntry :label |empty :value $ Some |
              assert= |nil $ :label nil-entry
              assert= None $ :value nil-entry
              assert= (Some false) (:value false-entry)
              assert= (Some 0) (:value zero-entry)
              assert= (Some |) (:value empty-entry)
            :tags $ #{} :unit :value-boundary
        'DemoValue $ %{} 'CodeEntry (:doc "|Concrete sample types used by the demo table.")
          :code $ quote $ defunion DemoValue Number String Tag Bool
            Fn Number $ -> Number
            List schema/NumericTree
            Set Number
            Map Tag schema/MixedTree
            , respo.schema/Element
          :schema $ quote UnionDef
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (store)
            let
                raw-states $ read-states store
                states $ bind-states-op raw-states schema/make-states-op
              div
                {} $ :style layout/container
                span $ {}
                keyed-> ({})
                  map-indexed data-table $ fn (idx entry)
                    keyed-element idx $ match (:value entry)
                      (:some value)
                        comp-section (>> states idx) (:label entry) value
                      (:none)
                        comp-section (>> states idx) (:label entry) None
                comp-inspect |States raw-states $ {}
          :schema $ quote $ Fn (Map Tag V) (-> respo.schema/Component) (:generics V) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry
            :name |binds-states-op-and-renders-via-value-inspector-hook
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                section-el $ comp-section
                  >> (.states sandbox) 0
                  , "|a list:" $ [] 1 2
                root-comp $ with-memo-frame $ fn ()
                  comp-container $ {} $ :states (.states sandbox)
                captured $ ref $ assert-type ([]) (List schema/Op)
                hetero-states $ data-states
                  bind-states-op ({}) schema/make-states-op
                  , false
                hetero-inspector $ use-value-inspector hetero-states $ [] 1 2
              assert= :div $ :name section-el
              assert= :comp-container $ :name root-comp
              .toggle!
                .with-level
                  use-value-inspector
                    >> (.states sandbox) 0
                    [] 1 2
                  , 1
                , d!
              assert= 1 $ .dispatch-count sandbox
              assert= true $ .folded? $ .with-level
                use-value-inspector
                  >> (.states sandbox) 0
                  [] 1 2
                , 1
              .toggle! hetero-inspector $ fn (op)
                fn-type $ Fn schema/Op (-> Unit) (:features :io :state)
                swap! captured $ fn (xs) (append xs op)
                , &unit
              assert= 1 $ count @captured
            :tags $ #{} :hooks :unit
        'comp-section $ %{} 'CodeEntry
          :code $ quote $ defn comp-section (states hint value)
            let
                inspector $ .with-level (use-value-inspector states value) 1
              div
                {} $ :style style-section
                span $ {} (:inner-text hint) (:style widget/style-hint)
                div
                  {} $ :style style-value
                  .ui inspector
          :schema $ quote $ Fn States String Value (-> respo.schema/Element) (:generics Value) (:features :io :state)
        'data-table $ %{} 'CodeEntry
          :code $ quote $ def data-table
            [] (DemoEntry :label "|a nil:" :value None)
              DemoEntry :label "|a number:" :value $ Some schema/a-number
              DemoEntry :label "|a string:" :value $ Some schema/a-string
              DemoEntry :label "|a tag:" :value $ Some schema/a-tag
              DemoEntry :label "|a bool:" :value $ Some schema/a-bool
              DemoEntry :label "|a function:" :value $ Some schema/a-function
              DemoEntry :label "|a list:" :value $ Some schema/a-list
              DemoEntry :label "|a vector:" :value $ Some schema/a-vector
              DemoEntry :label "|a hash-set:" :value $ Some schema/a-hash-set
              DemoEntry :label "|a nested vector:" :value $ Some schema/a-nested-vector
              DemoEntry :label "|a hash-map:" :value $ Some schema/a-hash-map
              DemoEntry :label "|a nested hash-map:" :value $ Some schema/a-nested-hash-map
              DemoEntry :label "|a mixed data:" :value $ Some schema/a-mixed-data
              DemoEntry :label "|an element" :value $ Some $ div ({})
                div $ {} $ :style style-section
                space-x 8
          :schema $ quote $ List DemoEntry
        'read-states $ %{} 'CodeEntry
          :doc "|Narrow the demo store's state tree while retaining the caller's map value type."
          :code $ quote $ defn read-states (store)
            match (get store :states)
              (:some raw)
                filter-map-kv
                  decode-map-as raw $ Map Dynamic Dynamic
                  fn (k v)
                    MapEntryDecision :keep (respo.schema/state-value k) (respo.schema/state-value v)
              (:none) ({})
          :schema $ quote $ Fn (Map Tag V) (-> States) (:generics V) (:features :erased-cache :js-ffi) (:open :decode)
        'style-section $ %{} 'CodeEntry
          :code $ quote $ def style-section
            {} (:display |flex) (:font-family |Verdana) (:padding "|8px 8px")
          :schema $ quote $ Map Tag String
        'style-value $ %{} 'CodeEntry
          :code $ quote $ def style-value ({})
          :schema $ quote $ Map Tag widget/StyleValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-value.comp.container $ :require
          respo.util.format :refer $ hsl
          respo-value.comp.value :refer $ use-value-inspector
          respo-value.schema :as schema
          respo.comp.space :refer $ space-x
          respo.comp.inspect :refer $ comp-inspect
          respo.core :refer $ defcomp <> div span keyed-> keyed-element >> data-states
          respo-value.style.layout :as layout
          respo-value.style.widget :as widget
          respo.schema :refer $ States StateValue
          respo.hooks :refer $ bind-states-op make-hook-sandbox
          respo.memo :refer $ with-memo-frame
    'respo-value.comp.value $ %{} 'FileEntry
      :defs $ {}
        'InspectedValue $ %{} 'CodeEntry
          :code $ quote $ defenum InspectedValue (:nil) (:number Number) (:string String) (:tag Tag) (:fn) (:bool Bool)
            :set $ List InspectedValue
            :list $ List InspectedValue
            :map $ Map respo.schema/StateValue InspectedValue
            :struct Tag $ Map Tag InspectedValue
            :enum String $ List InspectedValue
            :unknown String
          :schema $ quote EnumDef
        'StatesOpBuilder $ %{} 'CodeEntry
          :doc "|Callback constructing the application's :dispatch-op value for a :states update (cursor, next-state)."
          :code $ quote $ deftype StatesOpBuilder
            Fn (List StateValue) (Map Tag StateValue) (-> *dispatch-op) (:features :state)
        'ValueInspectorOps $ %{} 'CodeEntry
          :doc "|Polymorphic value inspector hook operations for configuring default expansion depth and reading or toggling root fold state."
          :code $ quote $ deftrait ValueInspectorOps
            .with-level $ Fn Self Number $ -> Self
            .level $ Fn Self $ -> Number
            .folded? $ Fn Self $ -> Bool
            .toggle! $ Fn Self
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
          :schema $ quote Trait
        'ValueInspectorPlugin $ %{} 'CodeEntry
          :doc "|Stateful RespoPlugin handle returned by `use-value-inspector` and `use-value-inspector-at`, exposing `.ui`, `.with-level`, `.level`, `.folded?`, and `.toggle!` without manual `StatesOpBuilder` threading."
          :code $ quote $ defstruct ValueInspectorPlugin (:impls RespoPlugin ValueInspectorOps) (:states respo.schema/States) (:inspected InspectedValue) (:level Number)
          :schema $ quote StructDef
        'ValueInspectorPlugin-RespoPlugin $ %{} 'CodeEntry
          :code $ quote $ defimpl ValueInspectorPlugin RespoPlugin
            .ui $ fn (self)
              comp-value-inspector (:states self) (:inspected self) (:level self)
          :schema $ quote Impl
        'ValueInspectorPlugin-ValueInspectorOps $ %{} 'CodeEntry
          :code $ quote $ defimpl ValueInspectorPlugin ValueInspectorOps
            .with-level $ fn (self level) (.assoc self :level level)
            .level $ fn (self) (:level self)
            .folded? $ fn (self)
              let
                  state $ read-state-data $ :states self
                read-folded state $ < (:level self) 1
            .toggle! $ fn (self d!)
              let
                  states $ :states self
                  cursor $ read-cursor states
                  state $ read-state-data states
                  folded? $ read-folded state $ < (:level self) 1
                  make-op $ inspector-states-op-builder states
                d! $ make-op cursor $ .assoc state :folded? (not folded?)
                , &unit
          :schema $ quote Impl
        'comp-bool $ %{} 'CodeEntry
          :code $ quote $ defn comp-bool (x)
            <> (str x)
              &merge widget/literal $ {} $ :color (hsl 320 100 40)
          :schema $ quote $ Fn Bool (-> respo.schema/Element)
        'comp-enum $ %{} 'CodeEntry
          :doc "|Render a nominal Enum value with its variant tag and expandable payload."
          :code $ quote $ defn comp-enum (states header payload level make-states-op)
            let
                cursor $ read-cursor states
                state $ read-state-data states
                folded? $ read-folded state $ < level 1
              if (empty? payload)
                div
                  {} $ :style widget/structure
                  <> header widget/only-text
                if folded?
                  div
                    toggle-props (&merge widget/structure style-folded) cursor state folded? make-states-op
                    <>
                      str header |~ $ .len payload
                      , widget/only-text
                  div
                    toggle-props (&merge widget/structure layout/row) cursor state folded? make-states-op
                    <> header widget/only-text
                    render-inspected-children states payload level make-states-op
          :schema $ quote $ Fn States String (List InspectedValue) Number StatesOpBuilder (-> respo.schema/Element) (:features :io :js-ffi :state)
        'comp-function $ %{} 'CodeEntry
          :code $ quote $ defn comp-function ()
            <> |fn $ &merge widget/literal $ {}
              :color $ hsl 0 90 70
          :schema $ quote $ Fn (-> respo.schema/Element)
        'comp-inspected-collection $ %{} 'CodeEntry
          :doc "|Render an inspected list or set with fold/unfold toggling."
          :code $ quote $ defn comp-inspected-collection (states prefix xs level make-states-op)
            let
                cursor $ read-cursor states
                state $ read-state-data states
                folded? $ read-folded state $ < level 1
              if
                and folded? $ not $ empty? xs
                div
                  toggle-props (&merge widget/structure style-folded) cursor state folded? make-states-op
                  <>
                    str prefix |~ $ .len xs
                    , widget/only-text
                div
                  toggle-props (&merge widget/structure layout/row) cursor state folded? make-states-op
                  <> prefix widget/only-text
                  render-inspected-children states xs level make-states-op
          :schema $ quote $ Fn States String (List InspectedValue) Number StatesOpBuilder (-> respo.schema/Element) (:features :io :js-ffi :state)
          :tags $ #{} :internal
        'comp-inspected-map $ %{} 'CodeEntry
          :doc "|Render an inspected map with fold/unfold toggling and heterogeneous keys."
          :code $ quote $ defn comp-inspected-map (states xs level make-states-op)
            let
                cursor $ read-cursor states
                state $ read-state-data states
                folded? $ read-folded state $ < level 1
              if
                and folded? $ not $ empty? xs
                div
                  toggle-props (&merge widget/structure style-folded) cursor state folded? make-states-op
                  <>
                    str |{}~ $ .len xs
                    , widget/only-text
                div
                  toggle-props (&merge widget/structure layout/row) cursor state folded? make-states-op
                  <> |{} widget/only-text
                  render-inspected-fields states xs level make-states-op
          :schema $ quote $ Fn States (Map StateValue InspectedValue) Number StatesOpBuilder (-> respo.schema/Element) (:features :io :js-ffi :state)
          :tags $ #{} :internal
        'comp-inspected-value $ %{} 'CodeEntry
          :doc "|Render an inspected value Element at `level` while deriving `*dispatch-op` state updates automatically from `states` via `respo.hooks/build-states-op`."
          :code $ quote $ defn comp-inspected-value (states v level)
            let
                inspector-states $ ensure-inspector-cursor states
              comp-value inspector-states v level $ inspector-states-op-builder inspector-states
          :schema $ quote $ Fn States T Number (-> respo.schema/Element) (:generics T) (:features :io :state)
          :tests $ [] $ %{} 'TestEntry (:name |renders-and-dispatches-in-hook-sandbox)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                item-states $ >> (.states sandbox) :items
                folded-el $ comp-inspected-value item-states ([] 10 20) 0
                expanded-el $ comp-inspected-value item-states ([] 10 20) 1
                inspector $ use-value-inspector item-states $ [] 10 20
              assert= 1 $ count $ :children folded-el
              assert= 2 $ count $ :children expanded-el
              assert= true $ .folded? inspector
              .toggle! inspector d!
              assert= 1 $ .dispatch-count sandbox
              assert= 2 $ count $ :children
                comp-inspected-value
                  >> (.states sandbox) :items
                  [] 10 20
                  , 0
            :tags $ #{} :hooks :unit
        'comp-list $ %{} 'CodeEntry
          :code $ quote $ defn comp-list (states x level make-states-op)
            let
                cursor $ read-cursor states
                state $ read-state-data states
                folded? $ read-folded state $ < level 1
              if
                and folded? $ not $ empty? x
                div
                  toggle-props (&merge widget/structure style-folded) cursor state folded? make-states-op
                  <>
                    str |[]~ $ .len x
                    , widget/only-text
                div
                  toggle-props (&merge widget/structure layout/row) cursor state folded? make-states-op
                  <> (str |[]) widget/only-text
                  render-children states x level make-states-op
          :schema $ quote $ Fn States (List T) Number StatesOpBuilder (-> respo.schema/Element) (:generics T) (:features :io :js-ffi :state)
        'comp-map $ %{} 'CodeEntry
          :code $ quote $ defn comp-map (states x level make-states-op)
            let
                cursor $ read-cursor states
                state $ read-state-data states
                folded? $ read-folded state $ < level 1
              if
                and folded? $ not $ empty? x
                div
                  toggle-props (&merge widget/structure style-folded) cursor state folded? make-states-op
                  <>
                    str |{}~ $ .len x
                    , widget/only-text
                div
                  toggle-props (&merge widget/structure layout/row) cursor state folded? make-states-op
                  <> |{} widget/only-text
                  render-fields states x level make-states-op
          :schema $ quote $ Fn States (Map K V) Number StatesOpBuilder (-> respo.schema/Element) (:generics K V) (:features :io :js-ffi :state)
        'comp-nil $ %{} 'CodeEntry
          :code $ quote $ defn comp-nil ()
            <> |nil $ &merge widget/literal $ {}
              :color $ hsl 320 80 60
          :schema $ quote $ Fn (-> respo.schema/Element)
        'comp-number $ %{} 'CodeEntry
          :code $ quote $ defn comp-number (x)
            <> (str x)
              &merge widget/literal $ {} $ :color (hsl 200 80 50)
          :schema $ quote $ Fn Number (-> respo.schema/Element)
        'comp-set $ %{} 'CodeEntry
          :code $ quote $ defn comp-set (states x level make-states-op)
            let
                cursor $ read-cursor states
                state $ read-state-data states
                folded? $ read-folded state $ < level 1
              if
                and folded? $ not $ empty? x
                div
                  toggle-props (&merge widget/structure style-folded) cursor state folded? make-states-op
                  <>
                    str |#{}~ $ .len x
                    , widget/only-text
                div
                  toggle-props (&merge widget/structure layout/row) cursor state folded? make-states-op
                  <> (str |#{}) widget/only-text
                  render-children states (.to-list x) level make-states-op
          :schema $ quote $ Fn States (Set T) Number StatesOpBuilder (-> respo.schema/Element) (:generics T) (:features :io :js-ffi :state)
        'comp-string $ %{} 'CodeEntry
          :code $ quote $ defn comp-string (x)
            span
              {} $ :style $ &merge widget/literal
                {}
                  :color $ hsl 110 20 56
                  :background-color $ hsl 30 100 97
              <> "|\"" $ {} $ :color (hsl 0 0 40 0.2)
              <> x
          :schema $ quote $ Fn String (-> respo.schema/Element) (:features :io)
        'comp-struct $ %{} 'CodeEntry
          :doc "|Render a nominal Struct value with its type name and expandable fields."
          :code $ quote $ defn comp-struct (states name-tag fields level make-states-op)
            let
                cursor $ read-cursor states
                state $ read-state-data states
                folded? $ read-folded state $ < level 1
                label $ .to-string name-tag
              if
                and folded? $ not $ empty? fields
                div
                  toggle-props (&merge widget/structure style-folded) cursor state folded? make-states-op
                  <>
                    str label |{}~ $ .len fields
                    , widget/only-text
                div
                  toggle-props (&merge widget/structure layout/row) cursor state folded? make-states-op
                  <> (str label |{}) widget/only-text
                  render-inspected-fields states fields level make-states-op
          :schema $ quote $ Fn States Tag (Map Tag InspectedValue) Number StatesOpBuilder (-> respo.schema/Element) (:features :io :js-ffi :state)
        'comp-tag $ %{} 'CodeEntry
          :code $ quote $ defn comp-tag (x)
            <> (str x)
              &merge widget/literal $ {} $ :color (hsl 200 90 60)
          :schema $ quote $ Fn Tag (-> respo.schema/Element)
        'comp-value $ %{} 'CodeEntry
          :code $ quote $ defn comp-value (states x level make-states-op)
            render-inspected states (inspect-value x) level make-states-op
          :schema $ quote $ Fn States T Number StatesOpBuilder (-> respo.schema/Element) (:generics T) (:features :io :js-ffi :state)
        'comp-value-inspector $ %{} 'CodeEntry
          :doc "|Internal component backing `ValueInspectorPlugin` `.ui`."
          :code $ quote $ defcomp comp-value-inspector (states inspected level)
            render-inspected states inspected level $ inspector-states-op-builder states
          :schema $ quote $ Fn States InspectedValue Number (-> respo.schema/Component) (:features :io :state)
          :tags $ #{} :internal
        'comp-vector $ %{} 'CodeEntry
          :code $ quote $ defn comp-vector (states x level make-states-op)
            let
                cursor $ read-cursor states
                state $ read-state-data states
                folded? $ read-folded state $ >= level 1
              if
                and folded? $ not $ empty? x
                div
                  toggle-props (&merge widget/structure style-folded) cursor state folded? make-states-op
                  <>
                    str |[]~ $ .len x
                    , widget/only-text
                div
                  toggle-props (&merge widget/structure layout/row) cursor state folded? make-states-op
                  <> (str |[]) widget/only-text
                  render-children states x level make-states-op
          :schema $ quote $ Fn States (List T) Number StatesOpBuilder (-> respo.schema/Element) (:generics T) (:features :io :js-ffi :state)
        'data-cursor->coord-keys $ %{} 'CodeEntry
          :doc "|Bridge a heterogeneous data-states cursor (List StateValue) to respo.hooks/build-states-op while preserving raw map keys."
          :code $ quote $ defn data-cursor->coord-keys (cursor)
            unsafe-coerce cursor $ List respo.schema/CoordKey
          :schema $ quote $ Fn (List StateValue)
            -> $ List respo.schema/CoordKey
            :features :erased-cache
            :open :decode
          :tags $ #{} :internal
        'ensure-inspector-cursor $ %{} 'CodeEntry
          :doc "|Default missing root :cursor to an empty list for hook-based value inspection while preserving malformed-cursor checks."
          :code $ quote $ defn ensure-inspector-cursor (states)
            match (get states :cursor)
              (:some _) states
              (:none)
                &map:assoc states :cursor $ []
          :schema $ quote $ Fn States (-> States)
          :tags $ #{} :internal
        'enum-header-of $ %{} 'CodeEntry
          :doc "|Extract nominal Enum type and variant label from to-lispy-string output."
          :code $ quote $ defn enum-header-of (lispy)
            let
                trimmed $ .strip-suffix (.strip-prefix lispy "|(") "|)"
                parts $ .split trimmed "| "
              match (nth parts 0)
                (:some head)
                  cond
                      = head |%::
                      let
                          type-name $ match (nth parts 1)
                            (:some t) (.strip-prefix t |')
                            (:none) |Enum
                          variant $ match (nth parts 2)
                            (:some v) v
                            (:none) |:unknown
                        str type-name "| " variant
                    (= head |::)
                      match (nth parts 1)
                        (:some v) (str "|:: " v)
                        (:none) |::
                    true |Enum
                (:none) |Enum
          :schema $ quote $ Fn String (-> String)
          :tags $ #{} :internal
          :tests $ [] $ %{} 'TestEntry (:name |parses-nominal-and-tuple-headers)
            :code $ quote $ do
              assert= "|Option :none" $ enum-header-of "|(%:: 'Option :none)"
              assert= "|Option :some" $ enum-header-of "|(%:: 'Option :some 42)"
              assert= "|:: :pair" $ enum-header-of "|(:: :pair 1 2)"
        'inspect-enum $ %{} 'CodeEntry
          :doc "|Decode a nominal enum variant tag and payload list on an explicit decode boundary."
          :code $ quote $ defn inspect-enum (x)
            let
                ev $ decode-map-as x Dynamic
                header $ enum-header-of $ to-lispy-string x
                params $ map
                  decode-map-as (&enum:params ev) (List Dynamic)
                  , inspect-value
              InspectedValue :enum header params
          :schema $ quote $ Fn T (-> InspectedValue) (:generics T) (:features :erased-cache :js-ffi) (:open :decode)
          :tags $ #{} :internal
        'inspect-struct-fields $ %{} 'CodeEntry
          :doc "|Decode nominal struct fields into a StateValue map on an explicit decode boundary."
          :code $ quote $ defn inspect-struct-fields (x)
            match (try-struct->map x)
              (:some raw-fields)
                filter-map-kv raw-fields $ fn (k v)
                  MapEntryDecision :keep k $ inspect-value v
              (:none) ({})
          :schema $ quote $ Fn T
            -> $ Map Tag InspectedValue
            :generics T
            :features :erased-cache :js-ffi
            :open :decode
          :tags $ #{} :internal
        'inspect-value $ %{} 'CodeEntry
          :code $ quote $ defn inspect-value (x)
            cond
                nil? x
                InspectedValue :nil
              (number? x) (InspectedValue :number x)
              (string? x) (InspectedValue :string x)
              (tag? x) (InspectedValue :tag x)
              (fn? x) (InspectedValue :fn)
              (bool? x) (InspectedValue :bool x)
              (set? x)
                InspectedValue :set $ map (.to-list x) inspect-value
              (list? x)
                InspectedValue :list $ map x inspect-value
              (map? x)
                InspectedValue :map $ foldl (&map:to-list x)
                  assert-type ({}) (Map StateValue InspectedValue)
                  fn (acc pair)
                    .assoc acc
                      respo.schema/state-value $ &list:nth pair 0
                      inspect-value $ &list:nth pair 1
              (&struct? x)
                InspectedValue :struct (&struct:get-name x) (inspect-struct-fields x)
              (enum? x) (inspect-enum x)
              true $ InspectedValue :unknown $ to-lispy-string x
          :schema $ quote $ Fn T (-> InspectedValue) (:generics T) (:features :erased-cache :js-ffi) (:open :reflect)
          :tests $ [] $ %{} 'TestEntry (:name |inspects-nominal-struct-and-enum)
            :code $ quote $ do
              match
                inspect-value $ div $ {}
                (:struct name-tag fields)
                  do (assert= :Element name-tag)
                    assert= true $ .some? $ get fields :name
                _ $ raise "|expected :struct for Element"
              match
                inspect-value $ Some 42
                (:enum header payload)
                  do (assert= "|Option :some" header)
                    assert= 1 $ .len payload
                _ $ raise "|expected :enum for Option :some"
              match (inspect-value None)
                (:enum header payload)
                  do (assert= "|Option :none" header)
                    assert= 0 $ .len payload
                _ $ raise "|expected :enum for Option :none"
        'inspector-states-op-builder $ %{} 'CodeEntry
          :doc "|Derive a `StatesOpBuilder` callback from `states` via `respo.hooks/build-states-op` while supporting heterogeneous `data-states` cursors."
          :code $ quote $ defn inspector-states-op-builder (states)
            let
                carrier $ &map:dissoc states :cursor
              fn (cursor next-state)
                build-states-op carrier (data-cursor->coord-keys cursor) next-state
          :schema $ quote $ Fn States (-> StatesOpBuilder) (:features :state)
          :tags $ #{} :internal
        'read-cursor $ %{} 'CodeEntry
          :doc "|Narrow a Respo component-state cursor at the framework boundary."
          :code $ quote $ defn read-cursor (states)
            map
              decode-map-as
                .unwrap $ get states :cursor
                List Dynamic
              , respo.schema/state-value
          :schema $ quote $ Fn States
            -> $ List StateValue
            :features :erased-cache :js-ffi
            :open :decode
        'read-folded $ %{} 'CodeEntry
          :doc "|Narrow the optional folded flag stored in dynamic component state."
          :code $ quote $ defn read-folded (state fallback)
            match (get state :folded?)
              (:some value)
                match (js-nullish->option value)
                  (:some raw) (decode-map-as raw 'Bool)
                  (:none) fallback
              (:none) fallback
          :schema $ quote $ Fn (Map Tag StateValue) Bool (-> Bool) (:generics StateValue) (:features :js-ffi)
          :tests $ []
            %{} 'TestEntry (:name |preserves-falsy-nil-and-rejects-non-bool)
              :code $ quote $ let
                  nil-val $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Bool
                        :features :js-ffi
                      , nil
                assert= true $ read-folded ({}) true
                assert= false $ read-folded
                  {} $ :folded? false
                  , true
                assert= true $ read-folded
                  {} $ :folded? nil-val
                  , true
              :tags $ #{} :unit :value-boundary
            %{} 'TestEntry (:expect-trap "|decode-map-as failed") (:name |rejects-non-bool-folded)
              :code $ quote $ read-folded
                {} $ :folded? |false
                , true
              :tags $ #{} :unit :value-boundary
        'read-state-data $ %{} 'CodeEntry
          :doc "|Narrow the dynamic component-state payload to the map used by this inspector."
          :code $ quote $ defn read-state-data (states)
            match (get states :data)
              (:some value)
                match value
                  (Option opt)
                    match opt
                      (:some raw)
                        filter-map-kv
                          decode-map-as raw $ Map Tag Dynamic
                          fn (k v)
                            MapEntryDecision :keep k $ respo.schema/state-value v
                      (:none) ({})
                  _ $ match (js-nullish->option value)
                    (:some raw)
                      filter-map-kv
                        decode-map-as raw $ Map Tag Dynamic
                        fn (k v)
                          MapEntryDecision :keep k $ respo.schema/state-value v
                    (:none) ({})
              (:none) ({})
          :schema $ quote $ Fn States
            -> $ Map Tag StateValue
            :features :erased-cache :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |permits-missing-or-none-and-rejects-non-map)
              :code $ quote $ do
                assert= 0 $ count $ read-state-data ({})
                assert= 0 $ count $ read-state-data
                  {} $ :data None
              :tags $ #{} :unit :value-boundary
            %{} 'TestEntry (:expect-trap "|decode-map-as failed") (:name |rejects-non-map-data)
              :code $ quote $ read-state-data
                {} $ :data 123
              :tags $ #{} :unit :value-boundary
        'render-children $ %{} 'CodeEntry
          :code $ quote $ defn render-children (states xs level make-states-op)
            keyed->
              {} $ :style $ &merge widget/style-children layout/column
              map-indexed xs $ fn (index child)
                keyed-element index $ comp-value (>> states index) child (dec level) make-states-op
          :schema $ quote $ Fn States (List T) Number StatesOpBuilder (-> respo.schema/Element) (:generics T) (:features :io :js-ffi :state)
        'render-fields $ %{} 'CodeEntry
          :code $ quote $ defn render-fields (states xs level make-states-op)
            keyed->
              {} $ :style $ &merge widget/style-children layout/column
              map-list-kv xs $ fn (field-key field-value)
                fn-type $ Fn K V $ -> respo.schema/ChildPair
                keyed-element (data-key field-key)
                  div
                    {} $ :style layout/row
                    comp-value states field-key 0 make-states-op
                    space-x 2
                    comp-value (data-states states field-key) field-value (dec level) make-states-op
          :schema $ quote $ Fn States (Map K V) Number StatesOpBuilder (-> respo.schema/Element) (:generics K V) (:features :io :js-ffi :state)
        'render-inspected $ %{} 'CodeEntry
          :doc "|Render an InspectedValue tree with fold/unfold state."
          :code $ quote $ defn render-inspected (states inspected level make-states-op)
            match inspected
              (:nil) (comp-nil)
              (:number n) (comp-number n)
              (:string s) (comp-string s)
              (:tag t) (comp-tag t)
              (:fn) (comp-function)
              (:bool b) (comp-bool b)
              (:set xs) (comp-inspected-collection states |#{} xs level make-states-op)
              (:list xs) (comp-inspected-collection states |[] xs level make-states-op)
              (:map m) (comp-inspected-map states m level make-states-op)
              (:struct name-tag fields) (comp-struct states name-tag fields level make-states-op)
              (:enum header payload) (comp-enum states header payload level make-states-op)
              (:unknown text)
                div $ {} (:style widget/style-unknown)
                  :inner-text $ str-spaced |unknown text
          :schema $ quote $ Fn States InspectedValue Number StatesOpBuilder (-> respo.schema/Element) (:features :io :js-ffi :state)
          :tags $ #{} :internal
        'render-inspected-children $ %{} 'CodeEntry
          :doc "|Render inspected child elements with indexed cursor states."
          :code $ quote $ defn render-inspected-children (states xs level make-states-op)
            keyed->
              {} $ :style $ &merge widget/style-children layout/column
              map-indexed xs $ fn (index child)
                keyed-element index $ render-inspected (>> states index) child (dec level) make-states-op
          :schema $ quote $ Fn States (List InspectedValue) Number StatesOpBuilder (-> respo.schema/Element) (:features :io :js-ffi :state)
          :tags $ #{} :internal
        'render-inspected-fields $ %{} 'CodeEntry
          :doc "|Render inspected map or struct fields while preserving raw field keys."
          :code $ quote $ defn render-inspected-fields (states xs level make-states-op)
            keyed->
              {} $ :style $ &merge widget/style-children layout/column
              map-list-kv xs $ fn (field-key field-value)
                fn-type $ Fn K InspectedValue $ -> respo.schema/ChildPair
                keyed-element (data-key field-key)
                  div
                    {} $ :style layout/row
                    comp-value states field-key 0 make-states-op
                    space-x 2
                    render-inspected (data-states states field-key) field-value (dec level) make-states-op
          :schema $ quote $ Fn States (Map K InspectedValue) Number StatesOpBuilder (-> respo.schema/Element) (:generics K) (:features :io :js-ffi :state)
          :tags $ #{} :internal
        'style-folded $ %{} 'CodeEntry
          :code $ quote $ def style-folded
            {}
              :background-color $ hsl 300 80 60
              :padding "|4px 6px"
              :color :white
              :border-radius |12px
          :schema $ quote $ Map Tag widget/StyleValue
        'toggle-props $ %{} 'CodeEntry
          :code $ quote $ defn toggle-props (style cursor state folded? make-states-op)
            respo.schema/DomProps :style (Some style) :on-click $ Some $ fn (e d!)
              fn-type $ Fn respo.schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              d! $ make-states-op cursor $ .assoc state :folded? (not folded?)
              , &unit
          :schema $ quote $ Fn (Map Tag widget/StyleValue) (List StateValue) (Map Tag StateValue) Bool StatesOpBuilder (-> respo.schema/DomProps)
        'use-value-inspector $ %{} 'CodeEntry
          :doc "|Create a `ValueInspectorPlugin` hook at `states` (defaulting `level` to `0`) implementing `respo.hooks/RespoPlugin` (`.ui`) and `ValueInspectorOps` (`.with-level`, `.level`, `.folded?`, `.toggle!`)."
          :code $ quote $ defn use-value-inspector (states v) (use-value-inspector-at states v 0)
          :schema $ quote $ Fn States T (-> ValueInspectorPlugin) (:generics T)
          :tests $ [] $ %{} 'TestEntry (:name |plugin-polymorphism-and-sandbox-toggle)
            :code $ quote $ let
                sandbox $ make-hook-sandbox
                d! $ .dispatcher sandbox
                render-plugin $ fn (p)
                  fn-type $ Fn P (-> respo.schema/Component) (:generics P)
                    :where $ P RespoPlugin
                    :features :io :state
                  .ui p
                child-count-of $ fn (comp)
                  fn-type $ Fn respo.schema/Component $ -> Number
                  match (:tree comp)
                    (:some tree)
                      match tree
                        (:element el)
                          count $ :children el
                        (:component _) 0
                    (:none) 0
                root-inspector $ use-value-inspector (.states sandbox) ([] 1 2)
                left $ use-value-inspector
                  >> (.states sandbox) :left
                  [] 10 20 30
                right $ use-value-inspector
                  >> (.states sandbox) :right
                  [] 10 20 30
                expanded $ .with-level left 1
                direct-at $ use-value-inspector-at
                  >> (.states sandbox) :at
                  [] 10 20
                  , 2
              assert= true $ .folded? root-inspector
              assert= 0 $ .level left
              assert= true $ .folded? left
              assert= 1 $ child-count-of $ render-plugin left
              assert= 1 $ .level expanded
              assert= false $ .folded? expanded
              assert= 2 $ child-count-of $ render-plugin expanded
              assert= 2 $ .level direct-at
              assert= false $ .folded? direct-at
              .toggle! left d!
              assert= 1 $ .dispatch-count sandbox
              let
                  left-next $ use-value-inspector
                    >> (.states sandbox) :left
                    [] 10 20 30
                  right-next $ use-value-inspector
                    >> (.states sandbox) :right
                    [] 10 20 30
                assert= false $ .folded? left-next
                assert= 2 $ child-count-of $ render-plugin left-next
                assert= true $ .folded? right-next
                assert= 1 $ child-count-of $ render-plugin right-next
            :tags $ #{} :hooks :unit
        'use-value-inspector-at $ %{} 'CodeEntry
          :doc "|Create a `ValueInspectorPlugin` hook at `states` with explicit initial expansion `level`."
          :code $ quote $ defn use-value-inspector-at (states v level)
            ValueInspectorPlugin :states (ensure-inspector-cursor states) :inspected (inspect-value v) :level level
          :schema $ quote $ Fn States T Number (-> ValueInspectorPlugin) (:generics T)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-value.comp.value $ :require
          respo.util.format :refer $ hsl
          respo-value.style.widget :as widget
          respo-value.style.layout :as layout
          respo.core :refer $ defcomp <> div span keyed-> keyed-element >> data-list-> data-states
          respo.comp.space :refer $ space-x
          respo.schema :refer $ States StateValue
          respo.memo :refer $ data-key
          respo.hooks :refer $ RespoPlugin build-states-op make-hook-sandbox
    'respo-value.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev? true
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |http://cdn.tiye.me/respo-value/) (:title |Value) (:icon |http://cdn.tiye.me/logo/respo.png) (:storage-key |respo-value)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-value.config
    'respo-value.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store schema/store
          :schema $ quote $ Ref (Map Tag respo.schema/StateValue)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            let
                store $ updater @*store op $ generate-id!
              reset! *store store
              render-app! render!
              , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            if ssr? $ render-app! realize-ssr!
            render-app! render!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            .unwrap $ query-selector |.app
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            match (js-nullish->option build-errors)
              (:some errors)
                let
                    show-hud-err! $ js-cast hud! $ Fn String JsObject (-> Unit)
                  show-hud-err! |error errors
              (:none)
                do (clear-cache!) (render-app! render!)
                  let
                      show-hud! $ js-cast hud! $ Fn String String (-> Unit)
                    show-hud! |ok~ |Ok
            println "|Code updated."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! (renderer)
            memo/with-memo-frame $ fn () $ renderer (mount-target) (comp-container @*store) dispatch!
          :schema $ quote $ Fn
            Fn respo.dom/DomElement respo.schema/Component
              Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            -> Unit
            :features :io :js-ffi :state
        'ssr? $ %{} 'CodeEntry
          :code $ quote $ def ssr?
            .some? $ query-selector |meta.respo-ssr
          :schema $ quote Bool
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-value.main $ :require
          respo.core :refer $ render! clear-cache! realize-ssr!
          respo-value.comp.container :refer $ comp-container
          respo-value.schema :as schema
          |bottom-tip :default hud!
          |./calcit.build-errors.mjs :default build-errors
          respo-value.updater :refer $ updater
          respo.ffi.browser :refer $ query-selector
          respo.memo :as memo
    'respo-value.schema $ %{} 'FileEntry
      :defs $ {}
        'MixedTree $ %{} 'CodeEntry (:doc "|混合演示常量的递归值类型；不用于限制公开查看器的任意异构输入。")
          :code $ quote $ defunion MixedTree Number String (List MixedTree) (Map Tag MixedTree)
          :schema $ quote UnionDef
        'NumericTree $ %{} 'CodeEntry
          :code $ quote $ defunion NumericTree Number (List NumericTree) (Map Tag NumericTree)
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry
          :doc "|Dispatch Op of the demo app, bound to the :dispatch-op type slot."
          :code $ quote $ defenum Op
            :states (List respo.schema/StateValue) respo.schema/StateValue
          :schema $ quote EnumDef
        'a-bool $ %{} 'CodeEntry
          :code $ quote $ def a-bool true
          :schema $ quote Bool
        'a-function $ %{} 'CodeEntry
          :code $ quote $ def a-function
            fn (x) (+ x 1)
          :schema $ quote $ Fn Number (-> Number)
          :tests $ [] $ %{} 'TestEntry (:name |increments-a-number)
            :code $ quote $ assert= 2 (a-function 1)
            :tags $ #{} :alpha4-boundary :unit
        'a-hash-map $ %{} 'CodeEntry
          :code $ quote $ def a-hash-map
            {} (:a 1) (:b 2)
          :schema $ quote $ Map Tag Number
        'a-hash-set $ %{} 'CodeEntry
          :code $ quote $ def a-hash-set (#{} 1 2 3)
          :schema $ quote $ Set Number
        'a-list $ %{} 'CodeEntry
          :code $ quote $ def a-list ([] 1 2 3 4)
          :schema $ quote $ List Number
        'a-mixed-data $ %{} 'CodeEntry
          :code $ quote $ def a-mixed-data
            {} $ :a $ [] 1 2
              {} $ :c |str
          :schema $ quote $ Map Tag MixedTree
        'a-nested-hash-map $ %{} 'CodeEntry
          :code $ quote $ def a-nested-hash-map
            {} (:a 1)
              :b $ {} (:c 3)
                :d $ {} $ :e 4
                :f 5
          :schema $ quote $ Map Tag NumericTree
        'a-nested-vector $ %{} 'CodeEntry
          :code $ quote $ def a-nested-vector
            [] 1 2
              [] 3 4 $ [] 5 6
              , 7
          :schema $ quote $ List NumericTree
        'a-number $ %{} 'CodeEntry
          :code $ quote $ def a-number 1
          :schema $ quote Number
        'a-string $ %{} 'CodeEntry
          :code $ quote $ def a-string "|a string"
          :schema $ quote String
        'a-tag $ %{} 'CodeEntry
          :code $ quote $ def a-tag :tg
          :schema $ quote Tag
        'a-vector $ %{} 'CodeEntry
          :code $ quote $ def a-vector ([] 1 2 3)
          :schema $ quote $ List Number
        'make-states-op $ %{} 'CodeEntry
          :code $ quote $ defn make-states-op (cursor next-state) (Op :states cursor next-state)
          :schema $ quote $ Fn (List respo.schema/StateValue) (Map Tag respo.schema/StateValue) (-> Op)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            {}
              :states $ {}
              :cursor $ []
          :schema $ quote $ Map Tag respo.schema/StateValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-value.schema
    'respo-value.style.layout $ %{} 'FileEntry
      :defs $ {}
        'column $ %{} 'CodeEntry
          :code $ quote $ def column
            {} (:display |flex) (:flex-direction |column) (:align-items |flex-start)
          :schema $ quote $ Map Tag String
        'container $ %{} 'CodeEntry
          :code $ quote $ def container
            {} $ :padding "|100px 24px"
          :schema $ quote $ Map Tag String
        'row $ %{} 'CodeEntry
          :code $ quote $ def row
            {} (:display |flex) (:flex-direction |row) (:align-items |flex-start)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-value.style.layout
    'respo-value.style.widget $ %{} 'FileEntry
      :defs $ {}
        'StyleValue $ %{} 'CodeEntry
          :code $ quote $ defunion StyleValue String Number Tag
          :schema $ quote UnionDef
        'literal $ %{} 'CodeEntry
          :code $ quote $ def literal
            {} (:line-height |16px) (:border-radius |4px) (:padding "|0px 4px")
              :color $ hsl 0 0 30
              :font-family "|Source Code Pro, menlo, monospace"
              :font-size |12px
              :display |inline-block
              :margin "|2px 4px"
              :box-shadow $ str "|0 0 1px " $ hsl 0 0 0 0.2
              :vertical-align |top
          :schema $ quote $ Map Tag String
        'only-text $ %{} 'CodeEntry
          :code $ quote $ def only-text
            {} (:pointer-events |none) (:font-size 14) (:line-height |20px)
          :schema $ quote $ Map Tag StyleValue
        'structure $ %{} 'CodeEntry
          :code $ quote $ def structure
            {} (:line-height |16px) (:border-radius |4px) (:padding "|0px 2px")
              :color $ hsl 180 80 70
              :font-family "|Source Code Pro, menlo, monospace"
              :font-size |12px
              :display |inline-block
              :margin "|1px 2px 1px 4px"
              :border-color $ hsl 0 0 80 0.3
              :border-style :solid
              :border-width "|1px 0 0 1px"
              :vertical-align |top
              :cursor |pointer
          :schema $ quote $ Map Tag StyleValue
        'style-children $ %{} 'CodeEntry
          :code $ quote $ def style-children
            {} (:display |inline-block) (:vertical-align |top) (:padding |0px)
          :schema $ quote $ Map Tag String
        'style-hint $ %{} 'CodeEntry
          :code $ quote $ def style-hint
            {} (:width |240px)
              :color $ hsl 0 0 50
              :font-size |14px
          :schema $ quote $ Map Tag String
        'style-unknown $ %{} 'CodeEntry
          :code $ quote $ def style-unknown
            {} (:color :red) (:font-size 12)
          :schema $ quote $ Map Tag StyleValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-value.style.widget $ :require
          respo.util.format :refer $ hsl
    'respo-value.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id) (; println store op)
            match op
              (:states cursor s) (update-states store cursor s)
              _ $ do (eprintln "|Unknown op:" op) store
          :schema $ quote $ Fn (Map Tag respo.schema/StateValue) respo-value.schema/Op String
            -> $ Map Tag respo.schema/StateValue
            :features :io :js-ffi
          :tests $ []
            %{} 'TestEntry (:name |preserves-mixed-cursor-and-store)
              :code $ quote $ let
                  store $ {}
                    :states $ respo.schema/state-value $ {}
                    :value $ respo.schema/state-value |unchanged
                  result $ updater store
                    respo-value.schema/Op :states ([] :value |branch 7) 42
                    , |test
                assert= (Some 42)
                  respo.cursor/get-state-at result $ [] :states :value |branch 7 :data
                assert= (Some |unchanged) (get result :value)
              :tags $ #{} :alpha4-boundary :unit
            %{} 'TestEntry (:name |preserves-root-none-payload)
              :code $ quote $ assert=
                {} $ :states $ {} (:data None)
                updater
                  {} $ :states $ {}
                  respo-value.schema/Op :states ([]) None
                  , |test
              :tags $ #{} :alpha4-boundary :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns respo-value.updater $ :require
          respo.cursor :refer $ update-states
          calcit.test :refer $ is= is-throws
