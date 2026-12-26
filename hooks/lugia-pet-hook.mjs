#!/usr/bin/env node
import { readFileSync, renameSync, writeFileSync } from 'node:fs';

const STATE_PATH = '/tmp/lugia-pet-state.json';

function parseEventFlag(argv) {
  for (let i = 2; i < argv.length; i += 1) {
    if (argv[i] === '--event' && argv[i + 1]) {
      return argv[i + 1];
    }
    if (argv[i].startsWith('--event=')) {
      return argv[i].slice('--event='.length);
    }
  }
  return '';
}

function readStdinSafe() {
  try {
    const raw = readFileSync(0, 'utf8');
    if (!raw || !raw.trim()) return {};
    const parsed = JSON.parse(raw);
    return parsed && typeof parsed === 'object' ? parsed : {};
  } catch {
    return {};
  }
}

function messageForTool(toolName) {
  const name = String(toolName || '').toLowerCase();
  if (!name) return '气旋攻击 · 正在施法中…';
  if (name.includes('command') || name.includes('shell') || name.includes('bash') || name.includes('terminal')) {
    return '气旋加速 · 执行命令中…';
  }
  if (name.includes('edit') || name.includes('write') || name.includes('replace')) {
    return '银翼执笔 · 编写代码中…';
  }
  if (name.includes('read') || name.includes('view') || name.includes('grep') || name.includes('find') || name.includes('search')) {
    return '深海洞察 · 检索线索中…';
  }
  if (name.includes('browser')) {
    return '苍穹巡航 · 检视页面中…';
  }
  if (name.includes('subagent') || name.includes('workflow') || name.includes('swarm')) {
    return '银翼协奏 · 协同作战中…';
  }
  return '气旋攻击 · 正在施法中…';
}

function computeStateUpdate(eventName, payload) {
  const toolName = payload?.toolCall?.name || payload?.toolName || '';
  switch (eventName) {
    case 'PreToolUse':
      return {
        state: 'aeroblast',
        message: messageForTool(toolName),
        event: 'PreToolUse',
        tool: toolName || undefined,
      };
    case 'PostToolUse':
      if (payload?.error) {
        return {
          state: 'idle',
          message: '稳住气流 · 调整航向中…',
          event: 'PostToolUse',
          tool: toolName || undefined,
        };
      }
      return {
        state: 'aeroblast',
        message: '气旋连击 · 稳步推进中…',
        event: 'PostToolUse',
        tool: toolName || undefined,
      };
    case 'PostInvocation':
      return {
        state: 'happy',
        message: '气旋攻击完成 ✨',
        event: 'PostInvocation',
      };
    case 'SessionStart':
      return {
        state: 'happy',
        message: '洛奇亚 · 银翼护航 ✨',
        event: 'SessionStart',
      };
    case 'Stop':
      if (payload?.terminationReason === 'USER_CANCELED') {
        return {
          state: 'idle',
          message: '收翼待命中 ~',
          event: 'Stop',
        };
      }
      return {
        state: 'happy',
        message: '任务圆满完成 ✨',
        event: 'Stop',
      };
    default:
      return null;
  }
}

function writeStateAtomically(data) {
  const tmpPath = `/tmp/.lugia-pet-state.${process.pid}.${Date.now()}.tmp`;
  try {
    writeFileSync(tmpPath, JSON.stringify(data), 'utf8');
    renameSync(tmpPath, STATE_PATH);
  } catch {
    // Best-effort only: never block or fail the agent loop.
  }
}

function main() {
  const flagEvent = parseEventFlag(process.argv);
  const payload = readStdinSafe();
  const eventName = flagEvent || String(payload.hookEventName || '');

  const update = computeStateUpdate(eventName, payload);
  if (update) {
    writeStateAtomically({
      ...update,
      updatedAt: Date.now(),
    });
  }

  if (eventName === 'PreToolUse') {
    process.stdout.write('{"decision":"allow"}');
  } else if (eventName === 'Stop') {
    process.stdout.write('{"decision":"stop"}');
  } else {
    process.stdout.write('{}');
  }
}

main();
