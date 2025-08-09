;; -*- mode: emacs-lisp; lexical-binding: t -*-
;; This file is loaded by Spacemacs at startup.
;; It must be stored in your home directory.

(defun dotspacemacs/layers ()
  "レイヤー設定"
  (setq-default
   ;; Base Configuration
   dotspacemacs-distribution 'spacemacs
   dotspacemacs-enable-lazy-installation 'unused
   dotspacemacs-ask-for-lazy-installation t
   dotspacemacs-configuration-layer-path '()

   dotspacemacs-configuration-layers
   '(typescript
     javascript
     ;; 基本レイヤー
     auto-completion
     better-defaults
     emacs-lisp
     git
     helm
     markdown
     multiple-cursors
     org
     spell-checking
     syntax-checking

     ;; レイアウト機能
     spacemacs-layouts

     ;; ファイルエクスプローラー
     (treemacs :variables
               treemacs-use-scope-type 'Perspectives
               treemacs-collapse-dirs 3
               treemacs-use-filewatch-mode t
               treemacs-use-follow-mode t
               treemacs-use-git-mode 'deferred)

     ;; デバッグ機能
     dap

     ;; LSP (Language Server Protocol)
     (lsp :variables
          lsp-headerline-breadcrumb-enable t
          lsp-lens-enable t
          lsp-modeline-code-actions-enable t
          lsp-modeline-diagnostics-enable t
          lsp-signature-auto-activate t
          lsp-signature-render-documentation t
          lsp-completion-provider :company-capf
          lsp-idle-delay 0.5)

     ;; 各種言語レイヤー
     (c-c++ :variables
            c-c++-backend 'lsp-clangd
            c-c++-enable-clang-format-on-save t)
     (go :variables
         go-backend 'lsp
         go-linter 'golangci-lint
         go-format-before-save t
         gofmt-command "goimports")
     typescript
     html
     lua
     toml
     latex
     themes-megapack
     github-copilot)

   dotspacemacs-frozen-packages '()
   dotspacemacs-excluded-packages '()
   dotspacemacs-install-packages 'used-only))

(defun dotspacemacs/init ()
  "Spacemacs起動時の初期設定"
  (setq-default
   ;; パフォーマンス設定
   dotspacemacs-byte-compile t
   dotspacemacs-gc-cons '(100000000 0.1)
   dotspacemacs-read-process-output-max (* 4 1024 1024)

   ;; UI設定
   dotspacemacs-themes '(doom-dracula)
   dotspacemacs-mode-line-theme 'doom
   dotspacemacs-maximized-at-startup t
   dotspacemacs-show-window-separators t

   ;; キーバインド設定
   dotspacemacs-leader-key "SPC"
   dotspacemacs-emacs-command-key "SPC"
   dotspacemacs-ex-command-key ":"
   dotspacemacs-emacs-leader-key "M-m"
   dotspacemacs-major-mode-leader-key ","
   dotspacemacs-line-numbers '(:relative t
                                         :size-limit-kb 1000)

   ;; エディタ挙動
   dotspacemacs-editing-style 'emacs
   dotspacemacs-auto-save-file-location 'cache
   dotspacemacs-search-tools '("rg" "ag" "pt" "ack" "grep")
   ))

(defun dotspacemacs/user-init ()
  "ユーザー定義の初期化処理"
  ;; 起動時のGC閾値を高く設定
  (setq gc-cons-threshold (* 100 1024 1024))
  ;; treemacsの内部変数を早期に定義してロードエラーを回避
  (defvar treemacs--buffer-name-prefix " *Treemacs-"))

(defun dotspacemacs/user-config ()
  "ユーザー定義の設定"
  (setq warning-suppress-log-types '((copilot)))
  (with-eval-after-load 'treemacs
    (setq treemacs-git-mode 'simple) ;; 他に 'extended や 'deferred も可能
    )

  ;; lsp-completion-providerの警告抑制
  (setq lsp-completion-provider :capf)

  ;; 背景にnilを指定していた場合の警告回避
  (set-face-attribute 'default nil :background 'unspecified)

  ;; copilotやpersp-modeの警告抑制（必要に応じて）
  (setq warning-suppress-log-types '((copilot) (persp-mode)))

  ;;;; グローバル設定
  ;;;; ==========================================================================
  (setq-default
   truncate-lines t      ; 長い行を折り返さない
   fill-column 100       ; 100桁で折り返す
   indent-tabs-mode nil  ; スペースでインデント
   standard-indent 4)    ; デフォルトのインデント幅

  ;;;; モード別設定
  ;;;; ==========================================================================

  ;; プログラミングモードのインデント設定
  (add-hook 'prog-mode-hook
            (lambda ()
              (unless (eq major-mode 'go-mode)
                (setq tab-width 4)
                (setq standard-indent 4))))

  ;; Go言語モードの個別設定
  (with-eval-after-load 'go-mode
    (add-hook 'go-mode-hook
              (lambda ()
                (setq indent-tabs-mode t) ; Goではタブを使用
                (setq tab-width 4)
                (setq standard-indent 4))))

  ;;;; Copilot 設定
  ;;;; ==========================================================================
  (with-eval-after-load 'copilot
    ;; プログラミングモードでCopilotを直接有効化
    (add-hook 'prog-mode-hook #'copilot-mode)
    ;; 補完の確定キーを設定
    (define-key copilot-completion-map (kbd "M-j") 'copilot-accept-completion))

  ;;;; キーバインド設定
  ;;;; ==========================================================================
  (global-set-key (kbd "C-c m") 'set-mark-command)

  (global-set-key (kbd "M-0") 'treemacs-select-window)
  (global-set-key (kbd "C-x t t") 'treemacs)
  ;; Emacsモードでも C-w h/j/k/l でウィンドウ移動する
  (global-set-key (kbd "C-c h") 'windmove-left)
  (global-set-key (kbd "C-c j") 'windmove-down)
  (global-set-key (kbd "C-c k") 'windmove-up)
  (global-set-key (kbd "C-c l") 'windmove-right)

  ;;;; 起動後処理
  ;;;; ==========================================================================
  (add-hook 'emacs-startup-hook
            (lambda ()
              ;; GC設定を通常に戻す
              (setq gc-cons-threshold (* 8 1024 1024))
              (message "Emacs ready in %.2f seconds."
                       (float-time
                        (time-subtract after-init-time before-init-time))))))

;; Emacs custom settings (auto-generated)
(defun dotspacemacs/emacs-custom-settings ()
  "Emacs custom settings.
This is an auto-generated function, do not modify its content directly, use
Emacs customize menu instead.
This function is called at the very end of Spacemacs initialization."
  (custom-set-variables
   ;; custom-set-variables was added by Custom.
   ;; If you edit it by hand, you could mess it up, so be careful.
   ;; Your init file should contain only one such instance.
   ;; If there is more than one, they won't work right.
   '(custom-safe-themes
     '("7fea145741b3ca719ae45e6533ad1f49b2a43bf199d9afaee5b6135fd9e6f9b8"
       "a368631abdadffb6882f9994637d7216167912311447f1ec02f9dc58e9cc62a9"
       "2d74de1cc32d00b20b347f2d0037b945a4158004f99877630afc034a674e3ab7"
       "2b0fcc7cc9be4c09ec5c75405260a85e41691abb1ee28d29fcd5521e4fca575b"
       "d97ac0baa0b67be4f7523795621ea5096939a47e8b46378f79e78846e0e4ad3d"
       "3061706fa92759264751c64950df09b285e3a2d3a9db771e99bcbb2f9b470037"
       "d12b1d9b0498280f60e5ec92e5ecec4b5db5370d05e787bc7cc49eae6fb07bc0"
       "8d3ef5ff6273f2a552152c7febc40eabca26bae05bd12bc85062e2dc224cde9a"
       "ff24d14f5f7d355f47d53fd016565ed128bf3af30eb7ce8cae307ee4fe7f3fd0"
       "4990532659bb6a285fee01ede3dfa1b1bdf302c5c3c8de9fad9b6bc63a9252f7"
       "8c7e832be864674c220f9a9361c851917a93f921fedb7717b1b5ece47690c098"
       "7de64ff2bb2f94d7679a7e9019e23c3bf1a6a04ba54341c36e7cf2d2e56e2bcc"
       "4d5d11bfef87416d85673947e3ca3d3d5d985ad57b02a7bb2e32beaf785a100e"
       "0325a6b5eea7e5febae709dab35ec8648908af12cf2d2b569bedc8da0a3a81c1"
       "36d4b9573ed57b3c53261cb517eef2353058b7cf95b957f691f5ad066933ae84"
       "19d62171e83f2d4d6f7c31fc0a6f437e8cec4543234f0548bad5d49be8e344cd"
       "8363207a952efb78e917230f5a4d3326b2916c63237c1f61d7e5fe07def8d378"
       "7478bc74ae421ad2103d4239176f71e6d55ef0be4eb874c328b862af5b93a857"
       "dfcd2b13f10da4e5e26eb1281611e43a134d4400b06661445e7cbb183c47d2ec"
       "7771c8496c10162220af0ca7b7e61459cb42d18c35ce272a63461c0fc1336015"
       "f1e8339b04aef8f145dd4782d03499d9d716fdc0361319411ac2efc603249326"
       "73434a894b58d29665b2b16fd1c2845883001a79e05ccb72318dfe4bdaf39191"
       "fd22a3aac273624858a4184079b7134fb4e97104d1627cb2b488821be765ff17"
       "3f24dd8f542f4aa8186a41d5770eb383f446d7228cd7a3413b9f5e0ec0d5f3c0"
       "3793b8a8e626a24a8e6aaba21a055473990bd7f2fb69c23e75bb07014d1007c8"
       "87fa3605a6501f9b90d337ed4d832213155e3a2e36a512984f83e847102a42f4"
       "9b9d7a851a8e26f294e778e02c8df25c8a3b15170e6f9fd6965ac5f2544ef2a9"
       "5244ba0273a952a536e07abaad1fdf7c90d7ebb3647f36269c23bfd1cf20b0b8"
       "5c7720c63b729140ed88cf35413f36c728ab7c70f8cd8422d9ee1cedeb618de5"
       "01f347a923dd21661412d4c5a7c7655bf17fb311b57ddbdbd6fce87bd7e58de6"
       "01f347a923dd21661412dc5a7c7655bf17fb311b57ddbdbd6fce87bd7e58de6"
       "8dbbcb2b7ea7e7466ef575b60a92078359ac260c91fe908685b3983ab8e20e3f"
       "9af2b1c0728d278281d87dc91ead7f5d9f2287b1ed66ec8941e97ab7a6ab73c0" default))
   '(org-startup-folded 'content)
   '(package-selected-packages
     '(ace-link add-node-modules-path afternoon-theme aggressive-indent alect-themes all-the-icons
                ample-theme ample-zen-theme amx anti-zenburn-theme apropospriate-theme auto-compile
                auto-highlight-symbol auto-yasnippet avy-jump-helm-line badwolf-theme
                birds-of-paradise-plus-theme bubbleberry-theme busybee-theme centered-cursor-mode
                cherry-blossom-theme chocolate-theme clean-aindent-mode clues-theme code-review
                color-theme-sanityinc-solarized color-theme-sanityinc-tomorrow column-enforce-mode
                company-auctex company-c-headers company-math company-reftex copilot copilot-chat
                counsel counsel-projectile cpp-auto-include cyberpunk-theme dakrone-theme dap-mode
                darkmine-theme darkokai-theme darktooth-theme define-word devdocs diminish
                dired-quick-sort disable-mouse disaster django-theme doom-modeline doom-themes
                dotenv-mode dracula-theme drag-stuff dumb-jump edit-indirect ef-themes elisp-def
                elisp-demos elisp-slime-nav emmet-mode emr espresso-theme eval-sexp-fu evil-anzu
                evil-args evil-cleverparens evil-escape evil-evilified-state evil-exchange
                evil-goggles evil-iedit-state evil-indent-plus evil-lion evil-lisp-state evil-matchit
                evil-mc evil-nerd-commenter evil-numbers evil-org evil-surround evil-tex
                evil-textobj-line evil-tutor evil-unimpaired evil-visual-mark-mode evil-visualstar
                exotica-theme expand-region eyebrowse eziam-themes fancy-battery farmhouse-themes
                flatland-theme flatui-theme flx flycheck-elsa flycheck-package flycheck-pos-tip
                flyspell-correct-helm flyspell-correct-ivy gandalf-theme gendoxy gh-md git-link
                git-messenger git-modes git-timemachine gitignore-templates gnuplot go-eldoc
                go-fill-struct go-gen-test go-guru go-impl go-rename go-tag godoctor golden-ratio
                google-c-style google-translate gotham-theme grandshell-theme grizzl
                gruber-darker-theme gruvbox-theme hc-zenburn-theme helm-ag helm-c-yasnippet
                helm-comint helm-company helm-descbinds helm-git-grep helm-ls-git helm-lsp helm-make
                helm-mode-manager helm-org helm-org-rifle helm-projectile helm-purpose helm-swoop
                helm-themes helm-xref hemisu-theme heroku-theme hide-comnt highlight-indentation
                highlight-numbers highlight-parentheses hl-todo holy-mode htmlize hungry-delete
                hybrid-mode import-js indent-guide info+ inkpot-theme inspector ir-black-theme ivy
                ivy-avy ivy-hydra ivy-purpose ivy-xref ivy-yasnippet jazz-theme jbeans-theme
                kaolin-themes light-soap-theme link-hint lorem-ipsum lsp-ivy lsp-latex lsp-origami
                lsp-ui lua-mode lush-theme macrostep madhat2r-theme markdown-toc material-theme
                minimal-theme modus-themes moe-theme molokai-theme monochrome-theme monokai-theme
                multi-line mustang-theme mwim nameless naquadah-theme noctilux-theme npm-mode
                obsidian-theme occidental-theme oldlace-theme omtose-phellack-themes open-junk-file
                org-cliplink org-contrib org-download org-mime org-pomodoro org-present org-projectile
                org-rich-yank org-superstar organic-green-theme orgit-forge overseer page-break-lines
                paradox password-generator pcre2el phoenix-dark-mono-theme phoenix-dark-pink-theme
                planet-theme popwin professional-theme purple-haze-theme quickrun railscasts-theme
                rainbow-delimiters rebecca-theme restart-emacs reverse-theme seti-theme smeargle
                smyx-theme soft-charcoal-theme soft-morning-theme soft-stone-theme solarized-theme
                soothe-theme space-doc spacegray-theme spacemacs-purpose-popwin
                spacemacs-whitespace-cleanup string-edit-at-point string-inflection subatomic-theme
                subatomic256-theme sublime-themes sunny-day-theme swiper symbol-overlay symon
                tango-2-theme tango-plus-theme tangotango-theme tao-theme term-cursor toc-org
                toml-mode toxi-theme treemacs-icons-dired treemacs-magit treemacs-persp
                treemacs-projectile twilight-anti-bright-theme twilight-bright-theme twilight-theme
                typescript-mode ujelly-theme underwater-theme undo-tree unfill vi-tilde-fringe
                volatile-highlights web-mode wgrep white-sand-theme winum writeroom-mode ws-butler
                yasnippet-snippets zen-and-art-theme zenburn-theme zonokai-emacs)))
  (custom-set-faces
   ;; custom-set-faces was added by Custom.
   ;; If you edit it by hand, you could mess it up, so be careful.
   ;; Your init file should contain only one such instance.
   ;; If there is more than one, they won't work right.
   '(default ((t (:background nil)))))
  )

