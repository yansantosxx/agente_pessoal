import { z } from "zod";

export const connectorKindSchema = z.enum([
  "openclaw",
  "whatsapp",
  "telegram",
  "google-calendar",
  "open-finance",
  "llm",
]);

export type ConnectorKind = z.infer<typeof connectorKindSchema>;

export const permissionLevelSchema = z.enum([
  "read",
  "write-reversible",
  "write-destructive",
  "financial-action",
  "tax-filing",
]);

export type PermissionLevel = z.infer<typeof permissionLevelSchema>;

export const connectorConfigSchema = z.object({
  id: z.string().min(1),
  kind: connectorKindSchema,
  displayName: z.string().min(1),
  enabled: z.boolean().default(false),
  permissions: z.array(permissionLevelSchema).default(["read"]),
  config: z.record(z.string()).default({}),
});

export type ConnectorConfig = z.infer<typeof connectorConfigSchema>;

export interface ConnectorHealth {
  connectorId: string;
  ok: boolean;
  checkedAt: string;
  message: string;
}

export interface ConnectorContext {
  requestId: string;
  userId: string;
  permission: PermissionLevel;
  signal?: AbortSignal;
}

export interface PersonalConnector {
  readonly id: string;
  readonly kind: ConnectorKind;
  health(context: ConnectorContext): Promise<ConnectorHealth>;
}

export interface ConfirmationRequest {
  actionId: string;
  title: string;
  summary: string;
  consequence: string;
  expiresAt: string;
  requiredPermission: Exclude<PermissionLevel, "read">;
}

export function requiresConfirmation(permission: PermissionLevel): boolean {
  return permission !== "read";
}

export function isHighImpact(permission: PermissionLevel): boolean {
  return permission === "financial-action" || permission === "tax-filing";
}

export function createConfirmationRequest(input: {
  actionId: string;
  title: string;
  summary: string;
  consequence: string;
  requiredPermission: Exclude<PermissionLevel, "read">;
  ttlMinutes?: number;
}): ConfirmationRequest {
  const ttlMinutes = input.ttlMinutes ?? 10;
  const expiresAt = new Date(Date.now() + ttlMinutes * 60_000).toISOString();

  return {
    actionId: input.actionId,
    title: input.title,
    summary: input.summary,
    consequence: input.consequence,
    requiredPermission: input.requiredPermission,
    expiresAt,
  };
}
