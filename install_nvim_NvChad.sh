curl -fsSL https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz -o /tmp/nvim.tar.gz

tar -xzf /tmp/nvim.tar.gz -C ~/.local --strip-components=1

rm /tmp/nvim.tar.gz

git clone https://github.com/NvChad/starter ~/.config/nvim



