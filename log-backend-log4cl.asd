(defsystem "log-backend-log4cl"
  :version "0.2.0"
  :description "log4cl backend for log-protocol"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ((:version "log-protocol" "0.2.0") "log4cl")
  :serial t
  :pathname "src"
  :components ((:file "package")
               (:file "backend"))
  :in-order-to ((test-op (test-op "log-backend-log4cl/tests"))))

(defsystem "log-backend-log4cl/tests"
  :depends-on ("log-backend-log4cl" (:version "rove" "0.15.1") (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "backend-test"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "tests failed for ~A" (component-name c)))))
