if command -v pyenv >/dev/null 2>&1; then
    eval "$(pyenv init -)"
fi

if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh" --no-use
fi

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

if command -v starship >/dev/null 2>&1; then
    export STARSHIP_CONFIG="$OCONF_DIR/shell/prompt/starship.toml"
    eval "$(starship init zsh)"
fi

for _f in "$OCONF_DIR"/shell/functions/*.zsh; do
    [ -r "$_f" ] && source "$_f"
done
unset _f
