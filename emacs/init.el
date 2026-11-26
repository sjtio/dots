;;; init.el -*- lexical-binding: t; no-byte-compile: t -*-
;;; Fonts
;;
;; Set up fonts before anything else so error messages during startup
;; were readable.
;;
;; Press "ga" to see information about the character at the position, font used,
;; faces, overlays, etc. (Press "<F1> k ga" to find out which command is bound
;; to "ga".)

(let* ((font "Iosevka") ;; <- replace with you font
       (spec (font-spec :family font :size 13.0 :weight 'normal)))
  (set-face-font 'default spec)
  (set-face-font 'fixed-pitch spec)
  ;; Prepend our font to the default fontset to make it the first fallback
  ;; candidate for itself. This matters when text is bold or italic and the
  ;; default font lacks glyphs for those styles but does provide them for the
  ;; regular style. With this change, Emacs will use the regular glyphs from
  ;; the default font when bold or italic variants are unavailable, instead of
  ;; falling back to a different font.
  ;;   BUG: Using `font-spec' with `set-fontset-font' doesn't work, despite
  ;; documentation claims it is.
  (set-fontset-font t 'unicode font nil 'prepend))

(require 'cl-macs)

(cl-defun helheim-set-fontset-font (font charsets &key (fontset t) add)
  "Force some code point diapasons to use particular FONT."
  (declare (indent 1))
  (dolist (charset charsets)
    (set-fontset-font fontset charset font nil add)))

(helheim-set-fontset-font "Symbols Nerd Font Mono"
  '((#xe5fa . #xe6b7) ;; Seti-UI + Custom  
    (#xe700 . #xe8ef) ;; Devicons  
    (#xed00 . #xf2ff) ;; Font Awesome  
    (#xe200 . #xe2a9) ;; Font Awesome Extension  
    (#xe300 . #xe3e3) ;; Weather  
    (#xf400 . #xf533) #x2665 #x26A1 ;; Octicons   ♥ ⚡
    (#x23fb . #x23fe) #x2b58 ;; IEC Power Symbols ⏻ ⏾ ⭘
    (#xf300 . #xf381) ;; Font Logos   
    (#xe000 . #xe00a) ;; Pomicons  
    (#xea60 . #xec1e) ;; Codicons  
    (#x276c . #x2771) ;; Heavy Angle Brackets ❬ ❱
    (#xee00 . #xee0b) ;; Progress  
    (#xf0001 . #xf1af0))) ;; Material Design Icons 󰀁 󱫰

;; In the modeline, we’re not restricted by a rigid grid, and non-monospace
;; Powerline symbols look better.
(helheim-set-fontset-font "Symbols Nerd Font"
  `(;; Powerline Symbols
    (#xe0a0 . #xe0a2) ;;  
    (#xe0b0 . #xe0b3) ;;  
    ;; Powerline Extra Symbols
    (#xe0b4 . #xe0c8) ;;  
    (#xe0cc . #xe0d7) ;;  
    #xe0a3 #xe0ca))   ;;  

;;; Helheim core

;; In case you use VPN. Also Emacs populates `url-proxy-services' variable
;; from: `https_proxy', `socks_proxy', `no_proxy' environment variables.
;; (setopt url-proxy-services '(("socks" . "127.0.0.1:10808")
;;                              ("https" . "127.0.0.1:10809"))
;;         gnutls-algorithm-priority "NORMAL:-VERS-TLS1.3")

(setq helheim-package-manager 'elpaca) ;; or 'straight
(require 'helheim-core)

;;; Color theme

(setup gruvbox-theme
  (:install gruvbox-theme :wait t)
  (load-theme 'gruvbox-dark-medium t))

;; Other variants: `gruvbox-dark-hard', `gruvbox-dark-soft'.
;; The Modus themes are still available (see `helheim-modus-themes').

;; I can recommend `leuven' theme for org-mode work. It has so many nice little
;; touches to spruce up org-mode elements that some users switch to it from
;; their usual dark doom or modus themes when working on org-mode projects.
;;   You may try it with ": load-theme" then type "leuven".
(setup leuven-theme (:install t))

;;; Line numbers, cursor line and fill-column indicator

;; Helheim draws a vertical line at `fill-column' (80, which shows up at screen
;; column 84 because the line numbers take 4 columns). Don't.
(remove-hook 'prog-mode-hook #'helheim-show-fill-column-indicator)

;; Line numbers: same background as the buffer, plus some padding. Emacs has no
;; option for padding after line numbers, so give the faces a box with a wide
;; vertical (left/right) edge in the buffer's background color. The horizontal
;; width is negative so the box is drawn inside the character cell and doesn't
;; make the lines taller. Re-applied on every theme change so it follows the
;; theme's colors.
(defun +line-number-faces-h (&rest _)
  "Blend line numbers into the buffer background and pad them."
  (when-let* ((bg (face-background 'default nil t))
              ((stringp bg)))
    (dolist (face '(line-number line-number-current-line))
      (set-face-attribute face nil
                          :background 'unspecified
                          :box `(:line-width (100 . -1) :color ,bg)))))

(add-hook 'enable-theme-functions #'+line-number-faces-h 80)
(+line-number-faces-h)

;; Cursor line. Helheim only enables it in special modes (Dired, etc.) while Hel
;; is in Emacs state, and hides it during selections. Enable it in editing
;; buffers in every Hel state and keep it while selecting, like Helix does (the
;; region face is drawn on top of it).
(setopt global-hl-line-buffers
        '(and (or (derived-mode . prog-mode)
                  (derived-mode . text-mode)
                  (derived-mode . conf-mode)
                  (derived-mode . special-mode)
                  (derived-mode . compilation-mode)
                  (derived-mode . dired-mode)
                  (derived-mode . org-agenda-mode))
              (not (derived-mode . image-dired-thumbnail-mode))
              (not minibufferp)))

;; Gruvbox's `hl-line' face has no `:extend', so the highlight would stop at the
;; end of the text instead of spanning the whole window.
(helheim-theme-set-faces 'gruvbox-dark-medium
  '(hl-line :background "#3c3836" :extend t))

;;; Prose: proportional font and heading sizes

;; Org and Markdown buffers use Inter for prose. `mixed-pitch' keeps code
;; blocks, inline code, tables, checkboxes, indentation, etc. in the monospace
;; font, so only the regular text changes.
(custom-set-faces
 '(variable-pitch ((t (:family "Inter")))))

(setup mixed-pitch
  (:install t)
  (:hook (org-mode-hook markdown-mode-hook markdown-ts-mode-hook) mixed-pitch-mode)
  ;; Hel sets the cursor shape per state; don't let mixed-pitch change it.
  (:setopt mixed-pitch-variable-pitch-cursor nil)
  (:after-load
    ;; mixed-pitch knows `markdown-mode' and Org faces, but not those of the
    ;; built-in `markdown-ts-mode' that Emacs 31 uses for Markdown files.
    (cl-callf append mixed-pitch-fixed-pitch-faces
      '(markdown-ts-code-block
        markdown-ts-code-span
        markdown-ts-indented-code-block
        markdown-ts-table
        markdown-ts-table-header
        markdown-ts-table-cell
        markdown-ts-table-delimiter-cell))))

;; Heading sizes, relative to the default font height. These only set `:height',
;; so heading colors still come from the theme. The `markdown-ts' headings
;; inherit `font-lock-function-name-face', which mixed-pitch keeps monospace, so
;; they also inherit `variable-pitch' (listed first, so it wins).
(custom-set-faces
 '(org-document-title ((t (:height 2.0))))
 '(org-level-1 ((t (:height 1.7))))
 '(org-level-2 ((t (:height 1.5))))
 '(org-level-3 ((t (:height 1.3))))
 '(org-level-4 ((t (:height 1.15))))
 '(org-level-5 ((t (:height 1.05))))
 '(org-level-6 ((t (:height 1.0))))
 '(org-level-7 ((t (:height 1.0))))
 '(org-level-8 ((t (:height 1.0))))
 '(markdown-ts-heading-1 ((t (:inherit (variable-pitch font-lock-function-name-face) :height 1.7))))
 '(markdown-ts-heading-2 ((t (:inherit (variable-pitch font-lock-function-name-face) :height 1.5))))
 '(markdown-ts-heading-3 ((t (:inherit (variable-pitch font-lock-function-name-face) :height 1.3))))
 '(markdown-ts-heading-4 ((t (:inherit (variable-pitch font-lock-function-name-face) :height 1.15))))
 '(markdown-ts-heading-5 ((t (:inherit (variable-pitch font-lock-function-name-face) :height 1.05))))
 '(markdown-ts-heading-6 ((t (:inherit (variable-pitch font-lock-function-name-face) :height 1.0))))
 ;; Same sizes for the non-tree-sitter `markdown-mode', if it is ever used.
 '(markdown-header-face-1 ((t (:height 1.7))))
 '(markdown-header-face-2 ((t (:height 1.5))))
 '(markdown-header-face-3 ((t (:height 1.3))))
 '(markdown-header-face-4 ((t (:height 1.15))))
 '(markdown-header-face-5 ((t (:height 1.05))))
 '(markdown-header-face-6 ((t (:height 1.0)))))

;;; Editing behaviour

;; Keep 5 lines of context above/below the cursor (Vim's `scrolloff').
;; Must come after `helheim-core', which sets it to 0.
(setopt scroll-margin 5)

;; Save file-visiting buffers to their actual files after 3 seconds of idle
;; time. This is separate from the crash-recovery `auto-save-mode' (#file#).
(setopt auto-save-visited-interval 3)
(auto-save-visited-mode 1)

;; Start with an empty *scratch* buffer.
(setopt initial-scratch-message nil)

;; Show the which-key popup immediately (Helheim defaults to 1.5 seconds).
(setopt which-key-idle-delay 0
        which-key-idle-secondary-delay 0)

;;; Essentials

(require 'helheim-minibuffer) ; Vertico + Marginalia
(require 'helheim-completion) ; Corfu + Orderless + Cape
(require 'helheim-search)     ; Consult + Deadgrep
(require 'helheim-keybindings)

(require 'helheim-ibuffer)    ; Buffers menu
(require 'helheim-dired)      ; File-manager
(require 'helheim-embark)     ; Context-aware action menus
(require 'helheim-modeline)   ; Normal people call this "status line"
(require 'helheim-outline)    ; See "Outline Mode" in Emacs manual
(require 'helheim-tab-bar)    ; Each tab represents a set of windows, as in Vim

;; Hide noisy buffers from `consult-buffer' (the buffer/file picker). They stay
;; alive and are still listed by `ibuffer'; use "<leader> b b" to find them.
;; Regexps are matched against the buffer name.
(setup consult
  (:after-load
    (cl-callf append consult-buffer-filter
      '("\\`\\*Messages\\*\\'"
        "\\`\\*Warnings\\*\\'"
        "\\`\\*Compile-Log\\*\\'"
        "\\`\\*Async-native-compile-log\\*\\'"
        "\\`\\*Async Shell Command\\*\\(<[0-9]+>\\)?\\'"
        "\\`\\*Shell Command Output\\*\\'"
        "\\`\\*Native-compile-Log\\*\\'"
        "\\`\\*elpaca-"))))

;;; Modeline

;; Active modeline one shade darker than gruvbox's `#665c54'. The inactive one
;; is `#3c3836', so the two stay distinguishable.
(helheim-theme-set-faces 'gruvbox-dark-medium
  '(mode-line :background "#504945"))

;; doom-modeline replaces `mode-line-format' wholesale (dropping the tag Hel
;; installs there) and its `modals' segment doesn't know about Hel. Prepend a
;; Helix-style mode indicator (NOR / INS / SEL / EMC) to that segment: dark text
;; on a gray (normal), blue (insert) or orange (select) background.
(defface +doom-modeline-hel-normal
  '((t (:foreground "#282828" :background "#a89984" :weight bold)))
  "Face for the Hel normal state tag (light gray).")

(defface +doom-modeline-hel-insert
  '((t (:foreground "#282828" :background "#83a598" :weight bold)))
  "Face for the Hel insert state tag (blue).")

(defface +doom-modeline-hel-select
  '((t (:foreground "#282828" :background "#fe8019" :weight bold)))
  "Face for the Hel select state tag (orange).")

(defface +doom-modeline-hel-emacs
  '((t (:foreground "#282828" :background "#d3869b" :weight bold)))
  "Face for the Hel emacs state tag (purple).")

(defun +doom-modeline-hel-state ()
  "Return a propertized Hel state indicator, or nil if Hel is inactive."
  (when (and doom-modeline-modal
             (bound-and-true-p hel-local-mode)
             (bound-and-true-p hel-state))
    (let* ((select (and (eq hel-state 'normal)
                        (bound-and-true-p hel--extend-selection)))
           (key (if select 'select hel-state))
           (spec (pcase key
                   ('normal '("NOR" . +doom-modeline-hel-normal))
                   ('insert '("INS" . +doom-modeline-hel-insert))
                   ('select '("SEL" . +doom-modeline-hel-select))
                   ('emacs  '("EMC" . +doom-modeline-hel-emacs))
                   (_       (cons (upcase (substring (symbol-name key) 0 (min 3 (length (symbol-name key)))))
                                  '+doom-modeline-hel-normal)))))
      (propertize (format " %s " (car spec))
                  'face (doom-modeline-face (cdr spec))
                  'help-echo (format "Hel state: %s" key)))))

(advice-add 'doom-modeline-segment--modals :filter-return
            (lambda (result)
              (if-let* ((hel (+doom-modeline-hel-state)))
                  (concat hel result)
                result)))

;;; Search

(require 'helheim-consult)  ; A set of search commands with preview
(require 'helheim-deadgrep) ; Interface for Ripgrep in Emacs

;;; IDE

(require 'helheim-xref)     ; Go to definition framework
(require 'helheim-snippets) ; Snippets engine

(require 'helheim-eglot)    ; eglot + flymake (both built-in)
;; or
;; (require 'helheim-flycheck) ; Diagnostics
;; (require 'helheim-lsp-mode) ; Lsp-mode

;;; Version control

(require 'helheim-magit)
(require 'helheim-diff-hl)  ; git gutter indicators

;;; Org mode

;; These variables must be set before `org' is loaded!
(setopt org-directory (expand-file-name "~/library/org/")
        ;; Which modules to load.
        ;; Place cursor on variable and press "M" to see all possible values.
        org-modules '(ol-bibtex ol-docview ol-info))

(require 'helheim-org)
(require 'helheim-org-node)
(require 'helheim-daily-notes)

;;; Major modes

(require 'helheim-cpp)
(require 'helheim-emacs-lisp)
(require 'helheim-json)
(require 'helheim-markdown)
(require 'helheim-lua)
(require 'helheim-sh)

;; Rust, Go and Python use the tree-sitter modes built into Emacs 31 (Helheim
;; sets `treesit-enabled-modes' to t and registers the grammars). Eglot already
;; knows the default servers: rust-analyzer, gopls and pylsp (or pyright /
;; basedpyright / ruff if installed and pylsp is not).
(setup rust-ts-mode
  (:hook rust-ts-mode-hook helheim-lsp))

(setup go-ts-mode
  (:hook (go-ts-mode-hook go-mod-ts-mode-hook) helheim-lsp))

(setup python-ts-mode
  (:hook python-ts-mode-hook helheim-lsp))

;;; Terminal emulators

(require 'helheim-ghostel) ; based on libghostty (Zig) -- same as in Ghostty
; (require 'helheim-vterm)   ; based on libvterm (C) -- same as in Neovim

;; Name shell terminal buffers "Term - COMMAND" while a command is running and
;; plain "Term" at the prompt. Ghostel fires `ghostel-command-start-functions'
;; and `ghostel-command-finish-functions' from the shell integration (OSC 133),
;; but the shell doesn't report the command text, so read it off the prompt
;; line. `ghostel--rename-managed' skips buffers you renamed by hand.
(defvar +ghostel-command-name-width 40
  "Maximum width of the command shown in a ghostel buffer name.")

(defun +ghostel-typed-command ()
  "Return the command line at the current prompt in this buffer, or nil."
  (when-let* ((start (ghostel-input-start-point)))
    (let ((command (save-excursion
                     (goto-char start)
                     (string-trim (buffer-substring-no-properties
                                   start (line-end-position))))))
      (unless (string-empty-p command)
        (truncate-string-to-width command +ghostel-command-name-width
                                  nil nil "…")))))

(defun +ghostel-name-running-command (buffer)
  "Rename ghostel BUFFER after the command that just started."
  (with-current-buffer buffer
    ;; Only real shells; `ghostel-exec' and compilation buffers keep their names.
    (when ghostel--shell-program
      (when-let* ((command (+ghostel-typed-command)))
        (ghostel--rename-managed (format "Term - %s" command))))))

(defun +ghostel-name-idle (buffer &rest _)
  "Rename ghostel BUFFER back to plain \"Term\" once its command finished."
  (with-current-buffer buffer
    (when ghostel--shell-program
      (ghostel--rename-managed "Term"))))

(add-hook 'ghostel-command-start-functions #'+ghostel-name-running-command)
(add-hook 'ghostel-command-finish-functions #'+ghostel-name-idle)

;;; LLM

; (require 'helheim-agent-shell)
; (require 'helheim-mcp-server)

;;; Extra facilities

; (require 'helheim-browser) ; Synchronize online text editor with Emacs buffer
; (require 'helheim-notmuch) ; Notmuch email client
; (require 'helheim-whisper) ; Speech to text conversion
; (require 'helheim-edit-indirect) ; Alternative "zn" binding

;;; init.el ends here
