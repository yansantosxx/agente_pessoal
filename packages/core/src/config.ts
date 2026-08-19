import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { z } from "zod";
import {
  connectorConfigSchema,
  type ConnectorConfig,
} from "@agente-pessoal/connector-sdk";

export const appConfigSchema = z.object({
  app: z.object({
    name: z.string().default("agente_pessoal"),
    version: z.string().default("0.1.0"),
    environment: z.enum(["local", "server"]).default("local"),
  }),
  paths: z.object({
    dataDir: z.string().min(1),
    logDir: z.string().min(1),
    secretsDir: z.string().min(1),
  }),
  security: z.object({
    allowShell: z.boolean().default(false),
    allowFinancialActions: z.boolean().default(false),
    allowTaxFiling: z.boolean().default(false),
    requireConfirmationForWrites: z.boolean().default(true),
  }),
  connectors: z.array(connectorConfigSchema).default([]),
});

export type AppConfig = z.infer<typeof appConfigSchema>;

export function defaultConfig(homeDir: string): AppConfig {
  const appDir = join(homeDir, ".agente_pessoal");

  return appConfigSchema.parse({
    app: {
      name: "agente_pessoal",
      version: "0.1.0",
      environment: "local",
    },
    paths: {
      dataDir: join(appDir, "data"),
      logDir: join(appDir, "logs"),
      secretsDir: join(appDir, "secrets"),
    },
    security: {
      allowShell: false,
      allowFinancialActions: false,
      allowTaxFiling: false,
      requireConfirmationForWrites: true,
    },
    connectors: [],
  });
}

export async function loadConfig(configPath: string): Promise<AppConfig> {
  const raw = await readFile(configPath, "utf8");
  return appConfigSchema.parse(JSON.parse(raw));
}

export async function saveConfig(configPath: string, config: AppConfig): Promise<void> {
  const validated = appConfigSchema.parse(config);
  await mkdir(dirname(configPath), { recursive: true, mode: 0o700 });
  await writeFile(configPath, `${JSON.stringify(validated, null, 2)}\n`, {
    encoding: "utf8",
    mode: 0o600,
  });
}

export function enabledConnectors(config: AppConfig): ConnectorConfig[] {
  return config.connectors.filter((connector) => connector.enabled);
}
