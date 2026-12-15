# Oracle-driven port of Apple private code (codecs, protocol messages)

Use when a tweak/app must reimplement something only Apple's private frameworks do (e.g. an RFB
encoding decoder, a proprietary client message).

## Procedure
1. **Capture real data first.** Add a debug user default to the app that dumps each raw message
   body to `/tmp/<name>/<idx>_<x>_<y>_<w>_<h>.bin` instead of decoding (stateful formats need
   arrival order). Copy captures INTO the project (`research/<name>_captures/<session>/`); the
   scratch dir is pruned.
2. **Oracle on macOS.** A small CLI `dlopen()`s the private framework, computes the ASLR slide
   from any exported symbol (`slide = dlsym(sym) - unslid(sym)` with
   `ipsw dyld symaddr <cache> --image <Image>`), calls the private function at
   `unslid(target) + slide`, and writes PNG/raw output. Derive the call signature and state setup
   from the CALLER's disassembly (`ipsw dyld disass <cache> --image <Image> -a <addr> -c <n>`),
   iterate crash-safely with fork-per-attempt. No debugger attach.
3. **Portable C port** (C99, runs on iPadOS too) plus a CLI over the same capture dir.
4. **Compare per message and on the final frame** (max abs diff, mismatched pixels, SHA1). Only
   bit-exact counts; then capture a longer/continuous session to hit message types the first
   capture missed, and repeat.
5. Integrate with a safe fallback (on decode error: dump the body, drop the encoding, request a
   full refresh in a known codec).

## Pitfalls
- Treat a subagent's "matches standard X" claims (tables, Huffman, IDCT) as unverified until the
  dumped bytes are compared; Apple variants differ in small table entries.
- A message type that is skipped instead of decoded still looks fine in a screenshot; require
  the compare tool to cover it.
- Server behaviour can depend on an extra client message the native viewer sends (e.g. Apple RFB
  `0x09` AutoFrameUpdate enables continuous updates); search the viewer's message writers when
  the server stops sending after a few seconds.
