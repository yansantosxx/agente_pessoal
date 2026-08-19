import { mkdtemp, readFile, stat } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { defaultConfig, loadConfig, saveConfig } from "../src/config.js";

describe("configuração local", () => {
  it("cria e recarrega a configuração padrão", async () => {
    const home = await mkdtemp(join(tmpdir(), "agente-pessoal-config-"));
    const configPath = join(home, ".agente_pessoal", "config.json");
    const config = defaultConfig(home);

    await saveConfig(configPath, config);
    const loaded = await loadConfig(configPath);

    expect(loaded.app.name).toBe("agente_pessoal");
    expect(loaded.security.allowFinancialActions).toBe(false);
    expect(loaded.security.allowTaxFiling).toBe(false);
    expect(JSON.parse(await readFile(configPath, "utf8"))).toEqual(loaded);
  });

  it("grava o arquivo de configuração com modo privado", async () => {
    const home = await mkdtemp(join(tmpdir(), "agente-pessoal-permissions-"));
    const configPath = join(home, ".agente_pessoal", "config.json");

    await saveConfig(configPath, defaultConfig(home));
    const mode = (await stat(configPath)).mode & 0o777;

    expect(mode).toBe(0o600);
  });
});
