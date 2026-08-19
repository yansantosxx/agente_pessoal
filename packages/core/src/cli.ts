#!/usr/bin/env node

import { appendFile, mkdir, access } from "node:fs/promises";
import { constants } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import {
  defaultConfig,
  enabledConnectors,
  loadConfig,
  saveConfig,
  type AppConfig,
} from "./config.js";

const appDir = join(homedir(), ".agente_pessoal");
const configPath = join(appDir, "config.json");
const fallbackLogPath = join(appDir, "logs", "app.log");

type Command = "init" | "doctor" | "status" | "help";

function getCommand(argv: string[]): Command {
  const candidate = argv[2] ?? "help";
  if (["init", "doctor", "status", "help"].includes(candidate)) {
    return candidate as Command;
  }
  return "help";
}

async function pathExists(path: string): Promise<boolean> {
  try {
    await access(path, constants.F_OK);
    return true;
  } catch {
    return false;
  }
}

async function writeLog(message: string, config?: AppConfig): Promise<void> {
  const logPath = config ? join(config.paths.logDir, "app.log") : fallbackLogPath;
  try {
    await mkdir(join(logPath, ".."), { recursive: true, mode: 0o700 });
    await appendFile(logPath, `[${new Date().toISOString()}] ${message}\n`, {
      encoding: "utf8",
      mode: 0o600,
    });
  } catch {
    // Logging must never prevent the user-facing command from completing.
  }
}

async function init(): Promise<void> {
  const config = defaultConfig(homedir());
  await mkdir(config.paths.dataDir, { recursive: true, mode: 0o700 });
  await mkdir(config.paths.logDir, { recursive: true, mode: 0o700 });
  await mkdir(config.paths.secretsDir, { recursive: true, mode: 0o700 });
  await saveConfig(configPath, config);
  await writeLog("Perfil local inicializado.", config);

  console.log(`agente_pessoal inicializado em ${appDir}`);
  console.log(`Configuração: ${configPath}`);
  console.log(`Log: ${join(config.paths.logDir, "app.log")}`);
}

async function doctor(): Promise<void> {
  const checks: Array<{ name: string; ok: boolean; detail: string }> = [];
  const configPresent = await pathExists(configPath);
  checks.push({
    name: "configuração",
    ok: configPresent,
    detail: configPresent ? configPath : "execute `agente-pessoal init`",
  });

  if (configPresent) {
    try {
      const config = await loadConfig(configPath);
      checks.push({
        name: "política financeira",
        ok: config.security.allowFinancialActions === false,
        detail: config.security.allowFinancialActions
          ? "ATENÇÃO: ações financeiras estão habilitadas"
          : "somente leitura",
      });
      checks.push({
        name: "protocolos fiscais",
        ok: config.security.allowTaxFiling === false,
        detail: config.security.allowTaxFiling
          ? "ATENÇÃO: protocolos fiscais estão habilitados"
          : "bloqueados",
      });
      checks.push({
        name: "shell",
        ok: config.security.allowShell === false,
        detail: config.security.allowShell ? "ATENÇÃO: shell habilitado" : "bloqueado",
      });
      checks.push({
        name: "conectores habilitados",
        ok: true,
        detail: enabledConnectors(config).map((connector) => connector.id).join(", ") || "nenhum",
      });
      await writeLog(
        `Diagnóstico concluído: ${checks.filter((check) => check.ok).length}/${checks.length} verificações OK.`,
        config,
      );
    } catch (error) {
      const detail = error instanceof Error ? error.message : "erro desconhecido";
      checks.push({ name: "validação da configuração", ok: false, detail });
      await writeLog(`Falha ao validar configuração: ${detail}`);
    }
  } else {
    await writeLog("Diagnóstico solicitado antes da inicialização.");
  }

  for (const check of checks) {
    console.log(`${check.ok ? "[OK]" : "[!!]"} ${check.name}: ${check.detail}`);
  }

  if (checks.some((check) => !check.ok)) {
    process.exitCode = 1;
  }
}

async function status(): Promise<void> {
  if (!(await pathExists(configPath))) {
    await writeLog("Status solicitado antes da inicialização.");
    console.log("agente_pessoal ainda não foi inicializado.");
    console.log("Execute: agente-pessoal init");
    return;
  }

  const config = await loadConfig(configPath);
  await writeLog("Status consultado.", config);
  console.log(`Produto: ${config.app.name} ${config.app.version}`);
  console.log(`Ambiente: ${config.app.environment}`);
  console.log(`Conectores ativos: ${enabledConnectors(config).length}`);
  console.log(`Confirmação para escrita: ${config.security.requireConfirmationForWrites ? "sim" : "não"}`);
  console.log(`Log: ${join(config.paths.logDir, "app.log")}`);
}

function help(): void {
  console.log(`agente_pessoal — assistente pessoal modular\n\nComandos:\n  init     cria a configuração local segura\n  doctor   verifica segurança e integridade\n  status   mostra o estado local\n  help     mostra esta ajuda`);
}

async function main(): Promise<void> {
  const command = getCommand(process.argv);

  switch (command) {
    case "init":
      await init();
      break;
    case "doctor":
      await doctor();
      break;
    case "status":
      await status();
      break;
    case "help":
    default:
      help();
      break;
  }
}

try {
  await main();
} catch (error) {
  const detail = error instanceof Error ? error.stack ?? error.message : String(error);
  await writeLog(`Erro não tratado: ${detail}`);
  console.error("A operação não foi concluída.");
  console.error(`Consulte o log: ${fallbackLogPath}`);
  process.exitCode = 1;
}
