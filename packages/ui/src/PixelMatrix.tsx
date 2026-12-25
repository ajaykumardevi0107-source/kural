"use client";

import React, { useEffect, useState } from "react";

export type PixelMatrixState = "idle" | "listening" | "thinking" | "speaking" | "done";

interface PixelMatrixProps {
  state: PixelMatrixState;
  sizePx?: number;
  label?: string;
}

const GRID = 24;

function computeCellOpacity(row: number, col: number, state: PixelMatrixState, tick: number): number {
  const cx = (GRID - 1) / 2;
  const cy = (GRID - 1) / 2;
  const dx = col - cx;
  const dy = row - cy;
  const dist = Math.sqrt(dx * dx + dy * dy);

  if (state === "idle") {
    const pulse = 8 + Math.sin(tick * 0.15) * 1.2;
    return dist < pulse && dist > pulse - 2.2 ? 0.35 : dist < 2.2 ? 0.55 : 0.05;
  }
  if (state === "listening") {
    const wave = Math.sin(col * 0.45 - tick * 0.35) * 4.5;
    return Math.abs(dy - wave) < 1.8 ? 0.9 : 0.08;
  }
  if (state === "thinking") {
    const angle = Math.atan2(dy, dx) + tick * 0.25;
    const arm = Math.cos(angle * 3);
    return dist < 10 && dist > 3 && arm > 0.25 ? 0.85 : 0.07;
  }
  if (state === "speaking") {
    const barHeight = 2.5 + Math.abs(Math.sin(col * 0.55 + tick * 0.45)) * 7;
    return Math.abs(dy) < barHeight && col % 2 === 0 ? 0.92 : 0.07;
  }
  // done: crisp geometric checkmark inside ring
  const isCheck =
    (col >= 6 && col <= 10 && Math.abs(row - (col + 5)) <= 1) ||
    (col > 10 && col <= 17 && Math.abs(row - (25 - col)) <= 1);
  return isCheck ? 1 : dist < 10.5 && dist > 9.2 ? 0.35 : 0.05;
}

export function PixelMatrix({ state, sizePx = 96, label }: PixelMatrixProps) {
  const [tick, setTick] = useState(0);

  useEffect(() => {
    const id = window.setInterval(() => setTick((t) => (t + 1) % 1000), 90);
    return () => window.clearInterval(id);
  }, []);

  const cells: React.ReactNode[] = [];
  for (let r = 0; r < GRID; r += 1) {
    for (let c = 0; c < GRID; c += 1) {
      const opacity = computeCellOpacity(r, c, state, tick);
      cells.push(
        <rect
          key={`${r}-${c}`}
          x={c * 4 + 0.5}
          y={r * 4 + 0.5}
          width={3}
          height={3}
          rx={0.6}
          fill="#18181B"
          fillOpacity={opacity}
        />
      );
    }
  }

  return (
    <div className="inline-flex flex-col items-center gap-2" aria-label={label ?? `Voice state: ${state}`}>
      <svg
        width={sizePx}
        height={sizePx}
        viewBox={`0 0 ${GRID * 4} ${GRID * 4}`}
        className="rounded-xl border border-zinc-200 bg-white p-1.5"
        role="img"
      >
        {cells}
      </svg>
      <span className="text-xs font-medium uppercase tracking-wider text-zinc-500">{state}</span>
    </div>
  );
}
