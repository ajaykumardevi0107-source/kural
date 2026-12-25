"use client";

import { useState } from "react";
import { Mic, Camera, ShieldCheck, BookOpen } from "lucide-react";
import { PixelMatrix, type PixelMatrixState } from "@kural/ui";

export default function WorkerHomePage() {
  const [voiceState, setVoiceState] = useState<PixelMatrixState>("idle");
  const [sampleText, setSampleText] = useState(
    "Machine 4-la motor romba heat aaguthu. Supervisor-ku inform pannunga."
  );

  return (
    <main className="mx-auto flex min-h-screen max-w-md flex-col justify-between px-4 py-6">
      <header className="flex items-center justify-between border-b border-zinc-200 pb-4">
        <div>
          <p className="text-xs font-medium uppercase tracking-wider text-zinc-500">KURAL Worker · குரல்</p>
          <h1 className="text-lg font-semibold text-zinc-900">Floor Maintenance Workspace</h1>
        </div>
        <span className="inline-flex items-center gap-1.5 rounded-full border border-zinc-200 bg-white px-2.5 py-1 text-xs font-medium text-zinc-600">
          <span className="h-2 w-2 rounded-full bg-green-600" />
          Ta + En
        </span>
      </header>

      <section className="my-6 flex flex-col items-center gap-6 rounded-2xl border border-zinc-200 bg-white p-6">
        <PixelMatrix state={voiceState} sizePx={112} />

        <div className="w-full space-y-2">
          <label className="block text-xs font-medium text-zinc-500" htmlFor="utterance">
            Spoken / Draft Utterance (Phase 2 Auth &amp; UI Shell)
          </label>
          <textarea
            id="utterance"
            rows={3}
            value={sampleText}
            onChange={(e) => setSampleText(e.target.value)}
            className="w-full rounded-lg border border-zinc-200 bg-[#FAFAFA] p-3 text-sm text-zinc-800 focus:border-zinc-400 focus:outline-none"
          />
        </div>

        <div className="flex w-full gap-2">
          <button
            type="button"
            onClick={() => setVoiceState((s) => (s === "listening" ? "thinking" : "listening"))}
            className="flex flex-1 items-center justify-center gap-2 rounded-lg bg-zinc-900 px-4 py-3 text-sm font-medium text-white hover:bg-zinc-800"
          >
            <Mic className="h-4 w-4" />
            {voiceState === "listening" ? "Stop Listening" : "Tap to Speak"}
          </button>
          <button
            type="button"
            onClick={() => setVoiceState("done")}
            className="inline-flex items-center justify-center gap-1.5 rounded-lg border border-zinc-200 bg-white px-3.5 py-3 text-sm font-medium text-zinc-700 hover:bg-zinc-50"
            title="Attach Photo Evidence"
          >
            <Camera className="h-4 w-4" />
          </button>
        </div>
      </section>

      <footer className="grid grid-cols-2 gap-3 text-xs text-zinc-600">
        <div className="flex items-center gap-2 rounded-xl border border-zinc-200 bg-white p-3">
          <ShieldCheck className="h-4 w-4 text-green-600" />
          <span>Human-Confirmed Execution</span>
        </div>
        <div className="flex items-center gap-2 rounded-xl border border-zinc-200 bg-white p-3">
          <BookOpen className="h-4 w-4 text-zinc-700" />
          <span>SOP Citations Ready</span>
        </div>
      </footer>
    </main>
  );
}
