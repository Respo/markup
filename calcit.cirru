
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                states $ bind-reel-states reel $ fn (cursor next-state)
                  fn-type $ Fn (List respo.schema/CoordKey) schema/StateValue $ -> schema/Op
                  let
                      next-data $ schema/read-editor-data $ Some next-state
                      next-content $ match (get next-data :content)
                        (:some value) (decode-map-as value String)
                        (:none) |
                    schema/Op :edit-content cursor next-content
                editor-slot $ use-state states schema/StateValue $ assert-type
                  schema/read-editor-data $ assert-type None $ Option schema/StateValue
                  , schema/StateValue
                state $ schema/read-editor-data $ Some (.get editor-slot)
                content $ .map (get state :content)
                  fn (value) (decode-map-as value String)
              div
                {} $ :class-name $ str-spaced css/global css/row
                textarea $ {} (:value content) (:placeholder |Content)
                  :class-name $ str-spaced css/expand css/textarea
                  :style $ {} $ :height |320px
                  :on-input $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn schema/Op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                    .set! editor-slot
                      assert-type
                        assoc state :content $ event-value e
                        , schema/StateValue
                      , d!
                space-x 8
                div
                  {} $ :class-name css/expand
                  <> "|This is some content with `code`"
                  space-x |8px
                  button $ {} (:class-name css/button) (:inner-text |Run)
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn schema/Op $ -> Unit
                        -> Unit
                      match content
                        (:some value) (println value)
                        (:none) (println None)
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :state
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |bind-reel-states-and-use-state)
            :code $ quote $ let
                initial-store $ schema/Store :states $ decode-map-as
                  {}
                    :cursor $ []
                    :data $ {} $ :other true
                  Map respo.schema/CoordKey schema/StateValue
                *reel-ref $ ref $ assert-type (reel.typed/new-reel initial-store) (reel.typed/State schema/Op schema/Store)
                apply-op $ fn (store op op-id op-time)
                  fn-type $ Fn schema/Store schema/Op String Number $ -> schema/Store
                  match op
                    (:edit-content cursor content)
                      let
                          states $ :states store
                          prev $ schema/read-editor-data $ respo.cursor/get-state-at states (conj cursor :data)
                        assoc store :states $ decode-map-as
                          respo.cursor/update-state-tree states cursor $ assoc prev :content content
                          Map respo.schema/CoordKey schema/StateValue
                    (:hydrate-storage data) data
                reel-d! $ fn (op)
                  fn-type $ Fn schema/Op (-> Unit) (:features :io :state)
                  reset! *reel-ref $ reel.typed/record-op apply-op @*reel-ref op |op-1 100
                  , &unit
                state-op $ fn (cursor next-state)
                  fn-type $ Fn (List respo.schema/CoordKey) schema/StateValue $ -> schema/Op
                  let
                      next-data $ schema/read-editor-data $ Some next-state
                      next-content $ match (get next-data :content)
                        (:some value) (decode-map-as value String)
                        (:none) |
                    schema/Op :edit-content cursor next-content
                default-state $ assert-type
                  schema/read-editor-data $ assert-type None $ Option schema/StateValue
                  , schema/StateValue
                states0 $ bind-reel-states @*reel-ref state-op
                slot0 $ use-state states0 schema/StateValue default-state
                data0 $ schema/read-editor-data $ Some (.get slot0)
              assert= ([]) (.cursor slot0)
              assert= (Some true) (get data0 :other)
              .set! slot0
                assert-type (assoc data0 :content "|hello hooks🐈") schema/StateValue
                , reel-d!
              let
                  states1 $ bind-reel-states @*reel-ref state-op
                  slot1 $ use-state states1 schema/StateValue default-state
                  data1 $ schema/read-editor-data $ Some (.get slot1)
                  rendered $ comp-container @*reel-ref $ fn (_control)
                    fn-type $ Fn reel.typed/Control (-> Unit) (:features :io :state)
                    , &unit
                assert= (Some "|hello hooks🐈") (get data1 :content)
                assert= (Some true) (get data1 :other)
                assert= :comp-container $ :name rendered
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require (respo-ui.css :as css)
          respo.css :refer $ defstyle
          respo.core :refer $ defcomp defeffect <> >> div button textarea span input event-value
          respo.comp.space :refer $ space-x
          reel.comp.reel :refer $ comp-typed-reel
          app.config :refer $ dev?
          app.schema :as schema
          reel.typed :refer $ bind-reel-states
          respo.hooks :refer $ use-state
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry
          :code $ quote $ defstruct Site (:storage-key String)
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site (Site :storage-key |workflow)
          :schema $ quote Site
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ js/console.log |Dispatch: op
            reset! *reel $ typed/record-op updater @*reel op (generate-id!)
              :timestamp $ date-now-snapshot
            render-app!
            , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            match
              storage-get $ :storage-key config/site
              (:some raw)
                let
                    notify! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                  match
                    match (try-parse-cirru-edn-as raw schema/Store)
                      (:ok parsed) (schema/decode-store parsed)
                      (:err _)
                        match
                          try-parse-cirru-edn-as raw $ Map Tag schema/StateValue
                          (:ok parsed-map) (schema/decode-store parsed-map)
                          (:err err)
                            do (notify! |error "|Invalid saved Markup state") (raise err)
                    (:some stored)
                      dispatch! $ schema/Op :hydrate-storage stored
                    (:none)
                      do (notify! |error "|Ignored invalid saved state")
                        raise "|Invalid saved Markup state; original archive retained"
              (:none) &unit
            render-app!
            listen-devtools! |k on-control!
            set-before-unload! $ fn (event) (persist-storage!)
            add-event-listener! |visibilitychange $ fn (event)
              match (visibility-state)
                (:hidden) (persist-storage!)
                _ &unit
            set-interval! persist-storage! 60000
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            .unwrap $ query-selector |.app
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            render-app!
            , &unit
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            println "|Saved at" $ :iso $ date-now-snapshot
            storage-set! (:storage-key config/site)
              format-cirru-edn $ :store @*reel
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                let
                    notify! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                  notify! |ok~ |Ok
              let
                  notify! $ js-cast hud! $ Fn String JsObject (-> Unit) (:features :io :js-ffi)
                notify! |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools!
          app.config :as config
          |./calcit.build-errors.mjs :default build-errors
          |bottom-tip :default hud!
          js-ffi.shared :refer $ date-now-snapshot
          reel.typed :as typed
          js-ffi.browser :refer $ add-event-listener! set-before-unload! set-interval! storage-get storage-set! visibility-state
          respo.ffi.browser :refer $ query-selector
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :edit-content (List respo.schema/CoordKey) String
            :hydrate-storage app.schema/Store
          :schema $ quote EnumDef
        'StateValue $ %{} 'CodeEntry
          :code $ quote $ defunion StateValue Bool Number String Tag (List app.schema/StateValue) (Map app.schema/StateValue app.schema/StateValue)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
          :schema $ quote StructDef
        'decode-store $ %{} 'CodeEntry
          :doc "|本地存档/旧存档的开放入口：已有 Store 保留身份，Map 验证后构造成 Store。states 是应用与 Reel 共用的异构 UI 状态树，不伪装成泛型关系。"
          :code $ quote $ defn decode-store (data)
            let
                result $ match (try-decode-map-as data 'app.schema/Store)
                  (:ok stored) (Result :ok stored)
                  (:err _)
                    match (try-struct->map data)
                      (:some fields) (try-decode-map-as fields 'app.schema/Store)
                      (:none) (Result :err "|Expected Markup Store")
              match result
                (:ok stored)
                  match (get stored.:states :cursor)
                    (:none) (Some stored)
                    (:some cursor)
                      match
                        try-decode-map-as cursor $ List respo.schema/CoordKey
                        (:ok _) (Some stored)
                        (:err _) None
                (:err message) None
          :schema $ quote $ Fn Input
            -> $ Option Store
            :generics Input
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |decode-and-validate-cursor)
            :code $ quote $ do
              assert= (Some store) (decode-store store)
              assert= true $ .some? $ decode-store
                parse-cirru-edn-as "|{} (:states $ {} (:cursor $ []) (:data $ {} (:content \"|旧版合成存档🐈\")))" $ Map Tag StateValue
              assert= true $ .some? $ decode-store
                parse-cirru-edn-as "|{} (:states $ {} (2 ({})) (|panel ({})))" $ Map Tag StateValue
              assert= None $ decode-store $ parse-cirru-edn-as "|{} (:states $ {} (:cursor |wrong))" (Map Tag StateValue)
              assert= None $ decode-store $ parse-cirru-edn-as "|{} (:states $ {} (true ({})))" (Map Tag StateValue)
            :tags $ #{} :unit
        'read-editor-data $ %{} 'CodeEntry
          :doc "|Normalizes the existing editor state while preserving its extension fields."
          :code $ quote $ defn read-editor-data (raw-option)
            let
                empty-data $ {} $ :content |
              match raw-option
                (:none) empty-data
                (:some value)
                  match
                    try-decode-map-as value $ Option Unit
                    (:ok _) empty-data
                    (:err _)
                      match (try-decode-map-as value Bool)
                        (:ok flag)
                          if (not flag) empty-data $ raise "|Expected editor data map"
                        (:err _)
                          match (try-struct->map value)
                            (:some fields)
                              decode-map-as fields $ Map app.schema/StateValue app.schema/StateValue
                            (:none)
                              decode-map-as value $ Map app.schema/StateValue app.schema/StateValue
          :schema $ quote $ Fn (Option T)
            -> $ Map StateValue StateValue
            :generics T
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |normalize-and-preserve)
              :code $ quote $ do
                assert=
                  {} $ :content |
                  read-editor-data $ assert-type None $ Option StateValue
                assert=
                  {} $ :content |
                  read-editor-data $ Some false
                assert=
                  {} (:content "|中文🐈") (:extra 0)
                  read-editor-data $ Some $ {} (:content "|中文🐈") (:extra 0)
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Expected editor data map") (:name |reject-invalid-bool)
              :code $ quote $ read-editor-data (Some true)
              :tags $ #{} :unit
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states $ {} $ :cursor ([])
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:edit-content cursor content)
                let
                    states $ :states store
                    previous $ app.schema/read-editor-data $ get-state-at states (conj cursor :data)
                  assoc store :states $ decode-map-as
                    update-state-tree states cursor $ assoc previous :content content
                    Map respo.schema/CoordKey app.schema/StateValue
              (:hydrate-storage data) data
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |edit-content-and-hydrate)
            :code $ quote $ let
                initial $ app.schema/Store :states $ decode-map-as
                  {}
                    :cursor $ []
                    :data $ {} $ :other true
                  Map respo.schema/CoordKey app.schema/StateValue
                edited $ updater initial
                  app.schema/Op :edit-content ([]) "|中文🐈"
                  , |op-1 1
                editor-data $ app.schema/read-editor-data $ get-state-at (:states edited) ([] :data)
                nested $ updater app.schema/store
                  app.schema/Op :edit-content ([] |panel 2) |nested
                  , |op-2 2
                nested-data $ app.schema/read-editor-data $ get-state-at (:states nested) ([] |panel 2 :data)
              assert= (Some "|中文🐈") (get editor-data :content)
              assert= (Some true) (get editor-data :other)
              assert= (Some |nested) (get nested-data :content)
              assert= edited $ updater app.schema/store (app.schema/Op :hydrate-storage edited) |op-3 3
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require
          respo.cursor :refer $ update-state-tree get-state-at
