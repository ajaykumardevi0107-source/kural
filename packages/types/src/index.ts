import { z } from "zod";

export const VoiceStateSchema = z.enum(["idle", "listening", "thinking", "speaking", "done"]);
export type VoiceState = z.infer<typeof VoiceStateSchema>;

export const MeSchema = z.object({
  user_id: z.string(),
  organization_id: z.string(),
  organization_name: z.string(),
  department_id: z.string().nullable(),
  email: z.string(),
  full_name: z.string(),
  role: z.enum(["worker", "supervisor", "admin"]),
  permissions: z.array(z.string()),
  preferred_language: z.string(),
});
export type MeProfile = z.infer<typeof MeSchema>;

export const ControlOverviewSchema = z.object({
  counts: z.object({
    waiting: z.number(),
    working: z.number(),
    stuck: z.number(),
    done: z.number(),
  }),
  department_completion: z.array(
    z.object({
      id: z.string(),
      name: z.string(),
      total: z.number(),
      done: z.number(),
      completion_pct: z.number(),
    })
  ),
  pending_approvals: z.array(z.record(z.unknown())),
  recent_incidents: z.array(z.record(z.unknown())),
});
export type ControlOverview = z.infer<typeof ControlOverviewSchema>;
