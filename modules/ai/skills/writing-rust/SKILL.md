---
name: writing-rust
description: Guidance, with examples, for idiomatic and expressive Rust code that reuses what already exists, encodes its invariants in types and does no needless work. Use before you write or change Rust code, when you plan a change to Rust code, and when you review Rust code.
---

# Writing Rust

The goal is Rust code that is simple, expressive and idiomatic: code that says what it does with the concepts and APIs
that Rust and its ecosystem already provide, so that a Rust programmer can read it without effort. That comes down to
four things:

- Reuse what already exists, rather than writing our own version.
- Design around types, so that the compiler checks the rules that the code relies on.
- Do no needless work.
- Keep a consistent style.

Each section covers one topic, and says what to prefer and what to avoid. The examples, in the lists and in the
tables, show common cases rather than every case, so look for other code of the same kind. This is guidance rather
than law: depart from it where following it would make the code worse, and be ready to say why. Follow the project's
conventions where they differ.

## Dependencies

Design the code around the APIs that already exist, in the standard library, in established crates, in the operating
system and in the project itself, rather than designing it first and then writing whatever the design needs. An
established crate is one that many projects use and that is still maintained, such as `thiserror`, `itertools` or
`nix`. Prefer a crate that the project already depends on. If none of those does the job but an established crate
does, add that crate as a dependency. If the version that the project uses lacks a function, check whether a newer
version has it, and update the dependency if so.

Write our own version only when the behavior that we need requires it, and then be ready to say what the existing API
can't do, for example that it doesn't support a platform that the project needs.

### The standard library and the operating system

For example:

| Avoid                                                                     | Prefer                                                                  |
| ------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| A loop that calls `write` until the whole buffer is written               | `Write::write_all`                                                      |
| `fs::read_link("/proc/self/exe")`                                         | `std::env::current_exe()`, which also works on platforms without `/proc` |
| A struct whose `Drop` impl only restores a value                          | `std::mem::DropGuard`                                                   |
| Raw `libc` calls                                                          | The wrappers of `nix` or `rustix`, which return a `Result` and take typed flags |

### Iterators

Use `itertools` whenever an iterator chain needs more than the standard library offers, rather than a loop or a
temporary collection. It has many helpers, among them `collect_vec`, `join`, `sorted`, `unique`, `exactly_one`,
`tuple_windows` and `partition_map`. For example:

| Avoid                                                                         | Prefer                                                                  |
| ----------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| `.collect::<Vec<_>>()` or `let foo: Vec<_> = bar.collect();`                  | `.collect_vec()`                                                        |
| `.collect::<Vec<_>>().join(", ")`                                             | `.join(", ")`                                                           |
| `let unique: HashSet<_> = all.iter().collect();` only to check for duplicates | `all.iter().all_unique()`                                               |

## Derive macros

Derive the code that only repeats the shape of a type, rather than writing it by hand. A derive stays correct when the
type changes, and it tells the reader at the type what the type supports. The crates below cover the common cases, and
other established crates cover more.

### Errors

Derive `Display` and `Error` with `thiserror`, as [Errors](#errors) describes.

### Conversions and operators

Derive the impls of newtypes and other small types with `derive_more`, rather than writing impls that only forward to
a field. It derives, among others, `From`, `Into`, `AsRef`, `Deref`, `Display`, `FromStr`, `Constructor` and the
arithmetic operators, such as `Add` and `Sum`:

```rust
#[derive(Clone, derive_more::AsRef, derive_more::Deref, derive_more::Display)]
#[as_ref(str)]
struct Slug(String);
```

### Enums and their names

Derive the conversions between an enum and the names of its variants with `strum`, rather than a `match` with one arm
per variant in `impl Display`, `impl FromStr` or an `as_str` method. It derives, among others, `Display`, `EnumString`,
`IntoStaticStr` and `EnumIter`:

```rust
#[derive(strum::Display, strum::EnumString)]
#[strum(serialize_all = "kebab-case")]
enum Format {
    Json,
    PrettyJson,
}
```

### Command lines

Parse command-line arguments with a struct that derives `clap::Parser`, with one variant of a `Subcommand` enum per
subcommand, rather than collecting `std::env::args()` into a `Vec<&str>` and matching on slices.

## Protocols

Exchange data between processes, or with files that other programs read, in an established format, rather than in an
ad-hoc protocol, such as lines of text that the receiver matches on, or fields that the code packs into bytes by hand.
The format then takes care of escaping, framing and errors, and both sides share one definition of each message.

### Formats

Prefer a binary format by default, such as `rkyv`, because data that people read is the exception rather than the
rule. Use a text format such as JSON only where people read or edit the data. When programs in other languages read
the data, define the messages in a schema language such as protobuf, and generate the types of each language from
the schema, for example with `prost` for Rust.

### Message types

Define the messages as Rust types, usually an enum with one variant per kind of message, and derive the format's
traits on them:

```rust
#[derive(rkyv::Archive, rkyv::Serialize, rkyv::Deserialize)]
enum Request {
    Open { path: String },
    Read { handle: u64, len: u64 },
    Close { handle: u64 },
}
```

### Framing

On a byte stream, such as a socket or a pipe, frame the messages with an existing codec, such as `tokio_util`'s
`LengthDelimitedCodec`, rather than with a length prefix or a delimiter that the code writes and parses by hand.

## Invariants

Rust's type system is strong enough to encode many invariants directly in the types, so that the compiler checks
them, and code that breaks them doesn't compile. Prefer that to a runtime check, a flag or a comment, which holds only
as long as every later change remembers it. Not every invariant fits in a type, though, so encode the ones that do
without contortions.

### States

Avoid fields that must agree with each other, such as `connected: bool` next to `socket: Option<TcpStream>`. Prefer
an enum whose variants hold only the data that is valid in each state:

```rust
enum Connection {
    Connecting,
    Connected { socket: TcpStream },
    Closed { reason: CloseReason },
}
```

Write a variant with more than one field, or with a field that needs explaining, as a struct variant. The doc of the
variant then says what the state means, and the doc of each field says what the field holds:

```rust
enum Event {
    /// The user pressed a key.
    Key {
        code: KeyCode,

        /// The modifier keys that were held down.
        modifiers: Modifiers,
    },

    /// The terminal changed its size.
    Resize {
        /// The new width, in columns.
        width: u16,

        /// The new height, in rows.
        height: u16,
    },
}
```

### Values

Check a value once, where it enters the program, and keep the validated value in a type that guarantees the invariant,
rather than checking the value again wherever the code uses it. Use a standard type when one already encodes the
invariant, such as `NonZeroUsize` for a count that can't be zero, or parse a configuration into a struct whose fields
have the right types.

When no existing type fits, define a newtype wrapper with a private inner field and a public fallible constructor that
checks the invariant:

```rust
#[derive(Debug, Clone, Copy, PartialEq, PartialOrd, derive_more::Display)]
pub struct Opacity(f32);

impl Opacity {
    pub fn new(value: f32) -> Option<Self> {
        (0.0..=1.0).contains(&value).then_some(Self(value))
    }

    pub fn get(self) -> f32 {
        self.0
    }
}
```

A newtype should encode an invariant rather than trivially wrapping data without restricting it. Because the inner
field is private and only `Opacity::new` creates an `Opacity`, every function that takes one can rely on it being a
valid value in `0.0..=1.0` (and never `NaN`) without checking it again. [`derive_more`](#conversions-and-operators)
derives forwarding impls such as `AsRef`, `Deref` and `Display` without exposing an unchecked `From`.

A newtype can also keep its constructor private so that only one owner can create values of it. For example, an
`Arena<T>` can return a typed ID whose constructor is private to the arena module, guaranteeing that callers can't
construct an arbitrary ID or index an `Arena<T>` with an ID from an `Arena<U>`.

### Order of calls

Many APIs must be used in a certain order: a connection must be open before it sends, a transaction must be committed
at most once, and a builder must be finished before its result is used. A flag that the code checks at runtime only
catches a call in the wrong order when that call runs. Moves can make the wrong order impossible to write instead. A
method that ends a phase takes `self` by value and returns the value that the next phase needs, so the old value can't
be used after the phase ends.

For example, a mock of an AI agent, which a test drives to answer messages in turns, can split the agent from the
turn:

```rust
impl Agent {
    /// Waits for the next user message, and starts a turn with it.
    pub async fn turn(self) -> (String, Turn) { … }
}

impl Turn {
    pub async fn text(&mut self, piece: impl Into<String>) { … }

    /// Ends the turn, and returns the agent for the next turn.
    pub async fn end(self) -> Agent { … }
}
```

A step after `turn.end()` and a second `agent.turn()` while a turn runs both use a moved value, so they don't
compile, and the agent no longer needs a flag for whether a turn is running. Mark such a value `#[must_use]` when
dropping it by mistake would lose something, and consider a `compile_fail` doc test for each guarantee, so that a
later change can't remove it unnoticed.

### Callers

Where a type can express who may call a function safely, prefer it to an `unsafe fn` with a `# Safety` section,
because the compiler then checks every caller. For example, a function that is only safe to call while a lock is held
can take a reference to the lock's guard, which only exists while the lock is held. Keep `unsafe` for the places where
no type can carry the invariant, such as FFI calls and raw memory, and keep each `unsafe` block small.

### Resources

Let ownership decide when a resource is released, rather than a sequence of `drop` calls at some point in a function.
Put the values in a scope that ends there, move them into the function or the struct that owns them, or wrap them in a
guard.

## Errors

An error is most useful when it reaches the place that handles it as a typed value with its causes attached, because
the code there can then match on it and report the whole chain of causes. So prefer structured errors, and avoid
error types that erase the type of the error, such as `anyhow::Error` or `Box<dyn Error>`, where a caller may need to
tell errors apart.

### Error types

Prefer an enum that derives its impls with `thiserror` to writing `impl Display` and `impl Error` by hand. Give each
failure that a caller may handle its own variant, put the context that the message needs in the variant's fields, and
mark the field that holds the cause with `#[source]` or `#[from]`:

```rust
#[derive(Debug, thiserror::Error)]
enum ConfigError {
    #[error("failed to read the config file {path}")]
    Read {
        path: PathBuf,

        #[source]
        source: io::Error,
    },

    #[error("failed to parse the config file")]
    Parse(#[from] toml::de::Error),
}
```

### Propagating errors

Keep an error typed on its way up. Avoid hiding it in an `io::Error`, as an `impl From<ParseError> for io::Error`
that calls `io::Error::other` does, and prefer to keep it as a variant of the caller's error type until the place that
handles it.

Avoid formatting an error into a string, as `format!("{context}: {error}")` does, because the string drops the type
and the chain of causes. Prefer to add the context as a field of a variant, as `ConfigError::Read` does with the path.

## Functions and modules

### Encapsulation

In Rust, free functions are the exception rather than the default. Behavior should generally live as a method on a
struct, enum or trait, so that data and the operations on it stay encapsulated together. A function whose parameter is
a reference to a type, such as `fn is_expired(session: &Session)`, should be a method of that type. Functions that
manage a resource's lifecycle, such as `start_server` and `stop_server`, should be methods of a `Server` type.

Reserve free functions for computations that run end to end on their own, such as a task body passed to `tokio::spawn`
or `std::thread::spawn`, or a module's entry point that constructs and wires up its types.

### Returning iterators

Never collect inside a callee to return a `Vec`, `HashSet` or other collection. Always return an iterator (such as
`impl Iterator`) and let the *caller* collect instead. Collecting in the callee forces an allocation and a collection
type on callers that only iterate, chain more adapters, count items or stop early, and forces callers that need a
different collection to allocate again. When two branches return different iterator types, unify them with `Either`
behind `impl Iterator` so that `Either` stays out of the signature; beyond two branches, collecting is fine.

### Wrappers

Avoid wrappers that only forward to a library function, even if they convert a flag or an error type, because they
only add a layer for the reader to look through. For example, drop
`fn errno(code: i32) -> io::Error { io::Error::from_raw_os_error(code) }` and call `io::Error::from_raw_os_error` at
each call site.

### Scope

Give each item the smallest scope that it needs. A constant that only one function uses should go inside that
function, especially when that saves repeating a `#[cfg]` on it.

### Visibility

Avoid restricted `pub` variants such as `pub(crate)`, `pub(super)` and `pub(in …)`; needing them is usually a sign of
bad module boundaries. Instead, control visibility at the `mod` declaration — a private `mod` versus a `pub mod`, with
`pub use` when a parent re-exports part of a private module — and use plain `pub` for the module's exported items.

A `pub` item inside a private `mod` is already reachable only from that module's parent and its descendants (so at the
crate root, only within the crate). Relying on the module hierarchy keeps item declarations shorter and forces
interface boundaries to be decided at the module level rather than item by item.

### Platform-specific code

Gate platform-specific code once, for a whole crate, module or build target: with a crate-level
`#![cfg(target_os = "linux")]`, on one `mod` declaration, or in the build files. Avoid repeating the `#[cfg]` on each
item and each `use`. A `use` that only code under a `#[cfg]` needs should go inside that code, such as the gated
function or module, so that the compiler doesn't report it as unused when the cfg is off.

## Ownership and borrowing

When the borrow checker rejects code, prefer to change who owns the data or what each part of the code borrows, rather
than to work around the borrow checker. A workaround such as a copy or shared mutable state costs time at runtime and
hides the problem in the design. For example:

| Avoid                                                                           | Prefer                                                                       |
| ------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| `.clone()` only to end a borrow                                                 | A borrow that ends earlier, or a move of the value to its one owner          |
| `.collect()` only to end a borrow of `self` before calling a `&mut self` method | Separate fields, so that the iterator and the method borrow different fields |
| `Rc<RefCell<T>>` or `Arc<Mutex<T>>` shared between parts of the code            | One owner of `T`, which the other parts pass `&mut` to or send messages to   |

## Needless work

Avoid work that the program doesn't need, even where the work is too small to slow it down. Each needless
allocation, copy or computation makes the reader wonder why it is there, and they add up across a code base.

### Allocations

For example:

| Avoid                                                                           | Prefer                                                                       |
| ------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| `.collect()` followed right away by a loop over the collection                  | The loop over the iterator                                                   |
| `.collect::<Vec<_>>().len()`                                                    | `.count()`                                                                   |
| A parameter of type `&String`, `&Vec<T>` or `&Box<T>`                           | `&str`, `&[T]` or `&T`, so that callers don't need to allocate the owned type |
| `.to_string()` or `.to_owned()` on an argument that the function only reads     | The borrowed value                                                           |
| `s.push_str(&format!(...))`                                                     | `write!(s, ...)`, which writes into `s` without a temporary `String`         |
| Boxing (`Box<dyn …>`) or `.collect()`ing to unify two types across branches    | `Either` (for example from `either`, `itertools` or `futures::future`), which unifies two concrete types without allocating, kept out of function signatures (for example in a local variable or behind `impl Trait`) |

### Copies

For example:

| Avoid                                                                           | Prefer                                                                       |
| ------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| `.clone()` of a value that the code doesn't use afterwards                      | A move of the value                                                          |
| Taking a reference only to `.clone()`, `.to_owned()` or `.to_string()` it       | Taking the owned value, so callers that already own it can move it without copying |
| `.to_vec()` of a slice only to iterate over it                                  | An iteration over the slice                                                  |
| `Arc<T>` for a value that never leaves its thread                               | `Rc<T>`, or a reference                                                      |

### Work done too early or too often

For example:

| Avoid                                                                           | Prefer                                                                       |
| ------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| `.unwrap_or(compute())` or `.ok_or(format!(...))`                               | `.unwrap_or_else(compute)` or `.ok_or_else(...)`, which only run on the other case |
| `map.contains_key(&key)` followed by `map.insert(key, ...)` or `map.get(&key)`  | `map.entry(key)`, which looks the key up once                                |
| `Regex::new` on every call                                                      | `regex::regex!`, which compiles the regex once                               |
| `.sort()` when the order of equal elements doesn't matter                       | `.sort_unstable()`, which doesn't allocate                                   |

## Styling

### Empty lines

Be generous with empty lines so that code has plenty of breathing room and reads as small, scannable sections rather
than dense walls of statements. When in doubt, add an empty line rather than leaving lines packed together.

Put an empty line between the members of a struct, enum, trait or `impl` block when they have doc comments,
attributes or more than one line. Short members without doc comments, such as the fields of a
`Point { x: f64, y: f64 }`, can stay together.

Inside functions and blocks, use empty lines consistently:

- Put an empty line before and after control flow constructs — `if`, `if let`, `let ... else`, `match`, `for`, `while`,
  `while let` and `loop` — whenever they are not at the very start or end of a block. Apply the same spacing inside
  their bodies and between multiline `match` arms.
- Keep only closely related short `let` bindings together, and put an empty line between distinct groups of variables
  and between variable declarations and the code that follows them.
- Put an empty line before and after multiline statements and expressions, such as iterator chains, closures and struct
  literals.
- Separate each logical phase of a function body — setup, each distinct step of the work, and the final return value or
  trailing expression at the end — so that every step stands out on its own.

```rust
fn summarize(sessions: &[Session], limit: usize) -> Summary {
    if sessions.is_empty() {
        return Summary::empty();
    }

    let now = Instant::now();
    let cutoff = now - Duration::from_secs(60);

    let mut active = 0;
    let mut expired = Vec::new();

    for session in sessions {
        if session.last_seen() < cutoff {
            expired.push(session.id());
            continue;
        }

        if let Some(owner) = session.owner() {
            tracing::debug!(id = %session.id(), %owner, "active session");
        }

        active += 1;

        if active >= limit {
            break;
        }
    }

    let longest = sessions
        .iter()
        .filter_map(|session| session.duration(now))
        .max();

    Summary {
        active,
        expired,
        longest,
    }
}
```

### Order of declarations

Order a file from top to bottom by its importance to a caller of the module, so that a reader can understand the API
by reading the file straight through from the top:

- Put `use` declarations at the top of the file, and `mod` declarations after them, including `#[cfg(test)] mod tests;`.
- Put public (`pub`) items before private items.
- Start the public section with the module's entry point or main type, meaning the item that a caller uses first, such
  as a `connect` function or the primary struct of the module.
- Follow each item with the supporting types that it takes or returns, in the order they appear in its signature, and
  put public constants after the types and functions that use them.
- Place each type's `impl` blocks right after its definition, with inherent `impl` blocks before trait `impl`s. Inside
  an `impl` block, put public methods before private helper methods, ordered from constructors and entry points through
  the main operations in the order a caller uses them.
- Put private implementation details after the public API in the same top-down order: internal types with their `impl`
  blocks first, then private helper functions (high-level before low-level), and private constants at the bottom of the
  file.

### String literals

Prefer multiline raw string literals (`r#"..."#`) with real newlines to multiline strings written with `\n` escapes
(`"a\nb\nc"`).

## Tests

### Location

Put the tests of `src/foo.rs` in `src/foo/tests.rs`, or in `src/foo/tests/` for several files, and declare them in
`src/foo.rs` with `#[cfg(test)] mod tests;`. These tests are a module of the crate, so they can use its private items.

Avoid integration tests, meaning tests in the `tests/` directory of the crate. Each of them is a separate crate that
only sees the crate's public API, and that Cargo builds and links as a separate binary. Write one only when the test
must use the crate as its users do, for example through the built binary or only through the public API.

### Checks

Check values with the standard assertions, so that a failed check panics with its message. For example:

| Avoid                                                          | Prefer                                                                       |
| -------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| `assert!(matches!(x, Pattern))`                                | `assert_matches!(x, Pattern)`                                                |
| A custom macro or function that prints a failed check and exits | `assert!`, `assert_eq!`, `assert_matches!`, or `?` on a `Result`            |

### Cases

When a new test would repeat an existing test with other input, add the input as a case of the existing test instead.
Write the cases with `rstest`'s `#[case]`, and turn the existing test into an `rstest` test if it isn't one yet.
