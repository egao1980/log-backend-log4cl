(in-package #:log-backend-log4cl)

(defclass log4cl-backend (log-protocol:stream-log-backend) ())

(defun make-log4cl-backend (&key stream file pattern)
  "A LOG4CL-BACKEND on STREAM, or appending to FILE. With neither it writes to
the current *ERROR-OUTPUT* (the STREAM-LOG-BACKEND default)."
  (when (and stream file)
    (error "Only one of STREAM or FILE may be supplied"))
  (cond (file
         (make-instance 'log4cl-backend
                        :stream (open file :direction :output
                                           :if-exists :append
                                           :if-does-not-exist :create)
                        :owns-stream t
                        :pattern pattern))
        (stream (make-instance 'log4cl-backend :stream stream :pattern pattern))
        (t (make-instance 'log4cl-backend :pattern pattern))))

(defun use-log4cl-backend (&key stream file pattern)
  "Bind LOG-PROTOCOL:*LOG-BACKEND* to a log4cl backend instance.
STREAM, FILE and PATTERN as in MAKE-LOG4CL-BACKEND."
  (setf log-protocol:*log-backend*
        (make-log4cl-backend :stream stream :file file :pattern pattern)))

(use-log4cl-backend)
