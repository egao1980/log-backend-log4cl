(in-package #:log-backend-log4cl/tests)

(deftest use-log4cl-backend-binds
  (let ((log-protocol:*log-backend* nil))
    (log-backend-log4cl:use-log4cl-backend)
    (ok (typep log-protocol:*log-backend* 'log-backend-log4cl:log4cl-backend))))

(deftest log4cl-backend-writes-text
  (let ((log-protocol:*log-backend* nil)
        (log-protocol:*log-context* nil)
        (log-protocol:*log-layout* :text)
        (log-protocol:*log-level* :info)
        (log-protocol:*log-filters* nil)
        (log-protocol:*log-async* nil)
        (line nil))
    (unwind-protect
         (setf line
               (with-output-to-string (out)
                 (log-backend-log4cl:use-log4cl-backend :stream out)
                 (log-protocol:configure :level :info :layout :text)
                 (log-protocol:info "hello log4cl")))
      (ignore-errors (log-protocol:shutdown-async)))
    (ok (search "INFO" line))
    (ok (search "hello log4cl" line))))

;;; Default sink: standard error. Standard output is the wire of a stdio server.

(defun call-with-captured-output (function)
  "Call FUNCTION with no backend configured. Values: what it wrote to
*STANDARD-OUTPUT* and to *ERROR-OUTPUT*."
  (let* ((out (make-string-output-stream))
         (err (make-string-output-stream))
         (*standard-output* out)
         (*error-output* err)
         (log-protocol:*log-backend* nil)
         (log-protocol:*log-context* nil)
         (log-protocol:*log-layout* :text)
         (log-protocol:*log-level* :info)
         (log-protocol:*log-filters* nil)
         (log-protocol:*log-async* nil))
    (funcall function)
    (values (get-output-stream-string out) (get-output-stream-string err))))

(deftest-parametrize default-sink-is-standard-error
    ((setup) :ids ("use" "make" "use-then-configure" "nil-stream")
     ((lambda () (log-backend-log4cl:use-log4cl-backend)))
     ((lambda () (setf log-protocol:*log-backend* (log-backend-log4cl:make-log4cl-backend))))
     ((lambda ()
        (log-backend-log4cl:use-log4cl-backend)
        (log-protocol:configure :level :info :layout :text)))
     ((lambda () (log-backend-log4cl:use-log4cl-backend :stream nil))))
  (multiple-value-bind (out err)
      (call-with-captured-output
       (lambda ()
         (funcall setup)
         (log-protocol:warn "to stderr")))
    (ok (string= "" out))
    (ok (search "to stderr" err))
    (ok (= 1 (count #\Newline err)))))

(deftest default-sink-outlives-a-rebinding
  (multiple-value-bind (out err)
      (call-with-captured-output
       (lambda ()
         (let* ((short-lived (make-string-output-stream))
                (*standard-output* short-lived)
                (*error-output* short-lived))
           (log-backend-log4cl:use-log4cl-backend)
           (close short-lived))
         (log-protocol:warn "after the rebinding")))
    (ok (string= "" out))
    (ok (search "after the rebinding" err))))

(deftest explicit-stream-is-kept
  (let ((mine (make-string-output-stream)))
    (multiple-value-bind (out err)
        (call-with-captured-output
         (lambda ()
           (log-backend-log4cl:use-log4cl-backend :stream mine)
           (log-protocol:configure :level :info :layout :text)
           (log-protocol:warn "to mine")))
      (ok (string= "" out))
      (ok (string= "" err))
      (ok (search "to mine" (get-output-stream-string mine))))))

(deftest file-sink-writes-to-the-file
  (uiop:with-temporary-file (:pathname file)
    (multiple-value-bind (out err)
        (call-with-captured-output
         (lambda ()
           (let ((backend (log-backend-log4cl:use-log4cl-backend :file file)))
             (unwind-protect (log-protocol:warn "to the file")
               (close (log-protocol:backend-stream backend))))))
      (ok (string= "" out))
      (ok (string= "" err))
      (ok (search "to the file" (uiop:read-file-string file))))))

(deftest stream-and-file-together-signal
  (uiop:with-temporary-file (:pathname file)
    (ok (signals (log-backend-log4cl:make-log4cl-backend
                  :stream *standard-output* :file file)))))
