# Package management

`homebrew/Brewfile` is the single source of truth for packages:

```sh
brew bundle --file=homebrew/Brewfile
brew bundle cleanup --file=homebrew/Brewfile   # removes unlisted packages
```

When adding a tool, add it to the Brewfile. Do not maintain a separate package list.
