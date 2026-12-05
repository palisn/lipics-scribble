#lang racket/base

;; Provides helpers for downloading lipics style files

(require file/untgz
         net/url
         racket/file
         racket/port
         sha)

(provide lipics-class-path
         lipics-cc-path
         lipics-logo-path
         download-lipics-files)

(define lipics-url "https://submission.dagstuhl.de/styles/download-tag/lipics/v2021.1.3/authors/tgz")
(define lipics-hash "b3aab06fab848016a954d15cbf0c1caf427c38ca8700c52f9ddd973c4cbacb48")

(define lipics-base-path
  (build-path (find-system-path 'addon-dir) "lipics-style-files"))
(define lipics-class-path (build-path lipics-base-path "lipics-v2021.cls"))
(define lipics-cc-path (build-path lipics-base-path "cc-by.pdf"))
(define lipics-logo-path (build-path lipics-base-path "lipics-logo-bw.pdf"))

;; Download lipics class file to the add-on directory
(define (download-lipics-files)
  (unless (directory-exists? lipics-base-path)
    (define tmp (make-temporary-file))
    (displayln (format "Downloading class file via ~a" lipics-url))
    (define out (open-output-file tmp #:exists 'truncate))
    (call/input-url (string->url lipics-url)
                    get-pure-port
                    (λ (in) (copy-port in out)))
    (close-output-port out)
    (define hash
      (with-input-from-file tmp
        (λ () (bytes->hex-string (sha256 (port->bytes (current-input-port)))))))
    (unless (equal? hash lipics-hash)
      (raise-arguments-error 'lipics
                             "Invalid SHA-256 hash for lipics tarball"
                             "expected" lipics-hash
                             "given" hash))
    ;; Don't make the directory until we have a valid download
    (make-directory lipics-base-path)
    (untgz tmp
           #:dest lipics-base-path
           #:strip-count 1
           #:filter (λ (path . _)
                      (regexp-match? #rx"lipics-v2021.cls$|cc-by.pdf$|logo-bw.pdf$"
                                     path)))))
