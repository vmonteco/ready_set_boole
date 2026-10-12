# Ready, Set, Boole (RSB):

This is my own 42's RSB project implementation in elisp (Emacs-Lisp).

## Build and run:

A script is available to do both:

```bash
./build_and_run.sh
```

### Build:

Since the deprecation of the historical builder and the switch to `buildx`, to build the image:

```bash
docker buildx build --nework=host [--build-arg PS1="${PS1}"] -t rsb .
```

### Run:

Either

```bash
docker run --rm --volume ./exercises:/app -ti rsb
```

or (from the repository root)

```
docker run --rm --mount type=bind,src=$(pwd)/exercises,dst=/app -ti rsb
```

`-v`/`--volume` and `--mount` options aren't absolutely necessary but would permit to modify the files from the host on the fly if necessary on defense. If ommitted, the content of `/app` will default to the content of `./exercises` at the time of the build.

## Exercises:
- [Exercise 00 - Adder](exercises/ex00)
- [Exercise 01 - Multiplier](exercises/ex01)
- [Exercise 02 - Gray code](exercises/ex02)
- [Exercise 03 - Boolean evaluation](exercises/ex03)
- [Exercise 04 - Truth table](exercises/ex04)
- [Exercise 05 - Negation Normal Form](exercises/ex05)

## Explanations on GNU Emacs and Emacs-Lisp:
Elisp (Emacs-Lisp) is a dialect specific to GNU-Emacs, typically interpreted by Emacs itself.
### Initial shebangs:
The shebangs can include emacs options which can be among:
- `-f func`: Execute function `func`.
- `-l file`/`--load file`: Load file `file`.
- `--script`: run as an interpreter mode.

Initially, the shebangs used to run the scripts were either:

- For the library files (Executable to run the implemented unit tests):
```
#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit --script
```
  Here, we load the Emacs-integrated ERT (Emacs-Lisp Regression Testing) tests framework, and execute the function `ert-run-tests-batch-and-exit`.

- For the `main.el` intended for demo during the defense:

  ```
  #!/usr/bin/env -S emacs -f main --script
  ```

  Here, we just run the function `main`.

## Nix/NixOS:

One issue I had with this project is the difference of Emacs versions on the different machines I worked on, including 42's dumps: an Elisp script working on an Emacs version isn't guaranteed to work on another. I used `nix-shell` with a pinned `nixpkgs` to ensure reproducibility on any Nix environment.

### `nix-shell` shebangs:

For reproduced interpreted scripts, `nix-shell` proposes its own shebang.
