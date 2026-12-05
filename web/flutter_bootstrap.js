{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  // Flutter only enables Wasm on Chromium by default. Opt Firefox and Safari in;
  // the loader still feature-detects WasmGC and falls back to JS when missing.
  config: {
    wasmAllowList: { gecko: true, webkit: true },
  },
  onEntrypointLoaded: async function(engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine({
        useColorEmoji: true
    });
    await appRunner.runApp();
    document.getElementById("loading")?.remove();
  }
});