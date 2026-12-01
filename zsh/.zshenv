# macOS の ssh は既定で LC_CTYPE を転送するが、その値 "UTF-8" は macOS 独自の
# ロケール名で Linux には存在しない。受け取ったまま使うと LC_CTYPE の設定に失敗し、
# 実質 C ロケールに落ちて vim や less で日本語が化ける。妥当な名前に読み替える。
if [ "${LC_CTYPE:-}" = "UTF-8" ]; then
    export LC_CTYPE=en_US.UTF-8
fi

[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
