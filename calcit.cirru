
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states $ :states store
                cursor $ match (get states :cursor)
                  (:none) ([])
                  (:some value)
                    match
                      try-decode-map-as value $ List respo.schema/CoordKey
                      (:ok checked) checked
                      (:err _) (raise "|Expected List cursor")
                state $ schema/read-editor-data $ respo.cursor/get-state-at states ([] :data)
                content $ .map (get state :content)
                  fn (value) (decode-map-as value String)
              div
                {} $ :class-name $ str-spaced css/global css/row
                textarea $ {} (:value content) (:placeholder |Content)
                  :class-name $ str-spaced css/expand css/textarea
                  :style $ {} $ :height |320px
                  :on-input $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn schema/Op $ -> Unit
                      -> Unit
                    d! $ schema/Op :edit-content cursor $ event-value e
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
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State schema/Op schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require (respo-ui.css :as css)
            respo.css :refer $ defstyle
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input event-value
            respo.comp.space :refer $ space-x
            reel.comp.reel :refer $ comp-typed-reel
            app.config :refer $ dev?
            app.schema :as schema
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Site (:storage-key String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site (Site :storage-key |workflow)
          :examples $ []
          :schema $ quote Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ js/console.log |Dispatch: op
            reset! *reel $ typed/record-op updater @*reel op (generate-id!)
              :timestamp $ date-now-snapshot
            render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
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
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            .unwrap $ query-selector |.app
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            println "|Saved at" $ :iso $ date-now-snapshot
            storage-set! (:storage-key config/site)
              format-cirru-edn $ :store @*reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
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
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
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
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :edit-content (List respo.schema/CoordKey) String
            :hydrate-storage app.schema/Store
          :examples $ []
          :schema $ quote EnumDef
        'StateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateValue Bool Number String Tag (List app.schema/StateValue) (Map app.schema/StateValue app.schema/StateValue)
          :examples $ []
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
          :examples $ []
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
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option Store
            :generics Input
            :open :decode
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
          :examples $ []
          :schema $ quote $ Fn (Option T)
            -> $ Map StateValue StateValue
            :generics T
            :open :decode
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :states $ {} $ :cursor ([])
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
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
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require $ respo.cursor :refer $ update-state-tree get-state-at
