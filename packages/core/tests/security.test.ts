import { describe, expect, it } from "vitest";
import {
  createConfirmationRequest,
  isHighImpact,
  requiresConfirmation,
} from "@agente-pessoal/connector-sdk";

describe("políticas de confirmação", () => {
  it("permite leitura sem confirmação", () => {
    expect(requiresConfirmation("read")).toBe(false);
    expect(isHighImpact("read")).toBe(false);
  });

  it("exige confirmação para escrita reversível", () => {
    expect(requiresConfirmation("write-reversible")).toBe(true);
    expect(isHighImpact("write-reversible")).toBe(false);
  });

  it("marca ações financeiras e fiscais como alto impacto", () => {
    expect(isHighImpact("financial-action")).toBe(true);
    expect(isHighImpact("tax-filing")).toBe(true);
  });

  it("cria confirmação com prazo curto por padrão", () => {
    const confirmation = createConfirmationRequest({
      actionId: "calendar.create.demo",
      title: "Criar evento",
      summary: "Criar reunião de teste amanhã às 10h.",
      consequence: "Um novo evento será salvo no Google Calendar.",
      requiredPermission: "write-reversible",
    });

    expect(confirmation.actionId).toBe("calendar.create.demo");
    expect(Date.parse(confirmation.expiresAt)).toBeGreaterThan(Date.now());
  });
});
