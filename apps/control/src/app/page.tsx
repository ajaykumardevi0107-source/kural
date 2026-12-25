import { Activity, AlertTriangle, CheckCircle2, Clock, ShieldAlert } from "lucide-react";

const SAMPLE_CARDS = [
  { label: "Waiting", value: "3", icon: Clock, tone: "text-zinc-700" },
  { label: "Stuck", value: "1", icon: AlertTriangle, tone: "text-red-600" },
  { label: "Working", value: "8", icon: Activity, tone: "text-zinc-900" },
  { label: "Done", value: "24", icon: CheckCircle2, tone: "text-green-600" },
];

export default function ControlDashboardPage() {
  return (
    <main className="mx-auto max-w-6xl px-6 py-8">
      <header className="mb-8 flex items-center justify-between border-b border-zinc-200 pb-5">
        <div>
          <p className="text-xs font-medium uppercase tracking-wider text-zinc-500">
            KURAL Control · Eagle Eye (Phase 2 Shell — Illustrative Preview)
          </p>
          <h1 className="mt-1 text-2xl font-semibold tracking-tight text-zinc-900">
            Operations Overview
          </h1>
        </div>
        <span className="inline-flex items-center gap-2 rounded-full border border-zinc-200 bg-white px-3 py-1.5 text-xs font-medium text-zinc-700">
          <span className="h-2 w-2 rounded-full bg-green-600" />
          Live · RBAC Enforced
        </span>
      </header>

      <section className="grid grid-cols-2 gap-4 sm:grid-cols-4">
        {SAMPLE_CARDS.map(({ label, value, icon: Icon, tone }) => (
          <div key={label} className="rounded-xl border border-zinc-200 bg-white p-5">
            <div className="flex items-center justify-between text-xs font-medium text-zinc-500">
              <span>{label}</span>
              <Icon className={`h-4 w-4 ${tone}`} />
            </div>
            <p className="mt-3 text-2xl font-semibold text-zinc-900">{value}</p>
          </div>
        ))}
      </section>

      <section className="mt-6 grid gap-6 lg:grid-cols-3">
        <div className="rounded-xl border border-zinc-200 bg-white p-5 lg:col-span-2">
          <h2 className="text-sm font-semibold text-zinc-900">Needs Your Attention</h2>
          <p className="mt-1 text-xs text-zinc-500">
            Live work-order approvals &amp; evidence reality checks connect here in Phase 5.
          </p>
          <div className="mt-4 divide-y divide-zinc-100">
            <div className="flex items-center justify-between py-3">
              <div>
                <p className="text-sm font-medium text-zinc-900">Motor overheating</p>
                <p className="text-xs text-zinc-500">Machine 04 · Maintenance</p>
              </div>
              <span className="rounded-md border border-red-200 bg-red-50 px-2.5 py-1 text-xs font-medium text-red-700">
                Review
              </span>
            </div>
          </div>
        </div>

        <div className="rounded-xl border border-zinc-200 bg-white p-5">
          <div className="flex items-center gap-2">
            <ShieldAlert className="h-4 w-4 text-zinc-700" />
            <h2 className="text-sm font-semibold text-zinc-900">Audit &amp; Policy Guard</h2>
          </div>
          <p className="mt-2 text-xs leading-relaxed text-zinc-600">
            Every AI-proposed operation requires human confirmation and writes an immutable,
            organization-scoped record to <code className="font-mono">audit_logs</code>.
          </p>
        </div>
      </section>
    </main>
  );
}
