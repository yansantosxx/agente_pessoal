import {
  type ConnectorContext,
  type ConnectorHealth,
  type PersonalConnector,
} from "@agente-pessoal/connector-sdk";

export interface OpenClawConnectorOptions {
  baseUrl?: string;
  requestTimeoutMs?: number;
}

function normalizeBaseUrl(value: string): string {
  return value.replace(/\/+$/, "");
}

export class OpenClawConnector implements PersonalConnector {
  readonly id = "openclaw" as const;
  readonly kind = "openclaw" as const;
  private readonly baseUrl: string;
  private readonly requestTimeoutMs: number;

  constructor(options: OpenClawConnectorOptions = {}) {
    this.baseUrl = normalizeBaseUrl(
      options.baseUrl ?? process.env.OPENCLAW_GATEWAY_URL ?? "http://127.0.0.1:18789",
    );
    this.requestTimeoutMs = options.requestTimeoutMs ?? 5_000;
  }

  async health(context: ConnectorContext): Promise<ConnectorHealth> {
    const checkedAt = new Date().toISOString();
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), this.requestTimeoutMs);

    try {
      const signal = context.signal
        ? AbortSignal.any([context.signal, controller.signal])
        : controller.signal;
      const response = await fetch(`${this.baseUrl}/healthz`, {
        method: "GET",
        signal,
      });

      return {
        connectorId: this.id,
        ok: response.ok,
        checkedAt,
        message: response.ok
          ? "Gateway OpenClaw respondeu ao health check."
          : `Gateway OpenClaw retornou HTTP ${response.status}.`,
      };
    } catch (error) {
      return {
        connectorId: this.id,
        ok: false,
        checkedAt,
        message:
          error instanceof Error
            ? `Gateway OpenClaw indisponível: ${error.message}`
            : "Gateway OpenClaw indisponível.",
      };
    } finally {
      clearTimeout(timeout);
    }
  }
}

export function createOpenClawConnector(
  options: OpenClawConnectorOptions = {},
): OpenClawConnector {
  return new OpenClawConnector(options);
}
