# Runtime notes

S1X is written in Luau and creates its interface with Roblox GUI instances.

The root loader uses `loadstring` and `game:HttpGet` to retrieve the runtime entrypoint. The entrypoint loads the source modules from the repository. Executors differ in HTTP support, hidden GUI functions, input routing, and script lifetime.

S1X checks for `gethui()` and uses it when available. When it is absent, the library falls back to the local player's `PlayerGui`. The interface does not depend on the executor `Drawing` API.

The library does not normalize every executor-specific environment. Test the loader and example in the exact client and executor combination you intend to support.
