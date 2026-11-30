#!/usr/bin/env node
/** Validate a Bravado v1 storyboard and optional voiceover cues. No dependencies. */
import { readFile } from 'node:fs/promises';
import { isDeepStrictEqual } from 'node:util';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

export function validate(data, voiceover) {
  const require = (condition, message) => { if (!condition) throw new Error(message); };
  const object = value => value !== null && typeof value === 'object' && !Array.isArray(value);
  const string = value => typeof value === 'string' && Boolean(value.trim());
  const number = value => typeof value === 'number' && Number.isFinite(value);
  require(object(data), 'Storyboard must be an object');
  require(data.schemaVersion === 1, 'schemaVersion must be 1');
  require(string(data.storyboardRevision), 'storyboardRevision must be a nonempty string');
  require(string(data.project), 'project must be nonempty');
  const total = data.targetDurationMs;
  require(number(total) && total > 0, 'targetDurationMs must be positive and finite');
  require(['estimated', 'audio-fitted'].includes(data.timingStatus), 'Invalid timingStatus');
  if (data.timingStatus === 'audio-fitted') require(string(data.audioTimingEvidence), 'audio-fitted requires audioTimingEvidence');
  require(Array.isArray(data.scenes) && data.scenes.length > 0, 'scenes must be a nonempty array');
  const sceneIds = new Set(), cueIds = new Set(), segmentIds = new Set(), expectedSegments = [];
  let end = 0;
  for (const scene of data.scenes) {
    require(object(scene), 'Every scene must be an object');
    const sid = scene.id;
    require(string(sid) && !sceneIds.has(sid), 'Scene IDs must be unique nonempty strings');
    sceneIds.add(sid);
    const start = scene.startMs, duration = scene.durationMs;
    require(number(start) && Math.abs(start - end) < 0.001, `${sid}: scene windows must be contiguous from zero`);
    require(number(duration) && duration > 0, `${sid}: duration must be positive and finite`);
    end = start + duration;
    require(Number.isFinite(end), `${sid}: scene end must be finite`);
    for (const field of ['headline', 'visualAction']) require(string(scene[field]), `${sid}: ${field} must be nonempty`);
    require(Array.isArray(scene.sourceReferences) && scene.sourceReferences.length > 0 && scene.sourceReferences.every(string), `${sid}: sourceReferences required`);
    require(['reuse', 'reconstruct', 'illustrate'].includes(scene.sourcing), `${sid}: invalid sourcing`);
    require(number(scene.readingHoldMs) && scene.readingHoldMs >= 0 && scene.readingHoldMs <= duration, `${sid}: readingHoldMs outside scene`);
    require(Array.isArray(scene.cues), `${sid}: cues must be an array`);
    for (const cue of scene.cues) {
      require(object(cue), `${sid}: cue must be an object`);
      require(string(cue.id) && !cueIds.has(cue.id), 'Cue IDs must be unique nonempty strings');
      cueIds.add(cue.id);
      require(number(cue.offsetMs) && cue.offsetMs >= 0 && cue.offsetMs <= duration, `${sid}: cue outside scene`);
      require(string(cue.meaning), `${sid}: cue meaning required`);
    }
    if (Object.hasOwn(scene, 'narration')) {
      const n = scene.narration;
      require(object(n), `${sid}: narration must be an object`);
      require(string(n.segmentId) && !segmentIds.has(n.segmentId), 'Narration segment IDs must be unique');
      segmentIds.add(n.segmentId);
      for (const field of ['spokenText', 'delivery']) require(string(n[field]), `${sid}: narration ${field} required`);
      require(Array.isArray(n.pronunciation) && n.pronunciation.every(string), `${sid}: pronunciation must be a string array`);
      expectedSegments.push({ sceneId: sid, segmentId: n.segmentId, startMs: start, durationMs: duration, spokenText: n.spokenText });
    }
  }
  require(Math.abs(end - total) < 0.001, 'Scene duration sum differs from targetDurationMs');
  if (voiceover !== undefined) {
    require(object(voiceover), 'Voiceover must be an object');
    for (const field of ['schemaVersion', 'storyboardRevision', 'timingStatus']) require(voiceover[field] === data[field], `Voiceover ${field} differs from storyboard`);
    require(Array.isArray(voiceover.segments) && voiceover.segments.every(s => object(s) && number(s.startMs) && number(s.durationMs)), 'Voiceover segments must have finite numeric timing');
    require(isDeepStrictEqual(voiceover.segments, expectedSegments), 'Voiceover segments differ from storyboard narration/order/timing');
  }
  return data.scenes.length;
}

export async function validateFiles(args) {
  if (!args[0] || args[0].startsWith('--') || (args.length !== 1 && !(args.length === 3 && args[1] === '--voiceover'))) {
    throw new Error('Usage: validate <storyboard.json> [--voiceover <voiceover-cues.json>]');
  }
  const data = JSON.parse(await readFile(args[0], 'utf8'));
  const cues = args.length === 3 ? JSON.parse(await readFile(args[2], 'utf8')) : undefined;
  const count = validate(data, cues);
  return `Valid storyboard: ${count} scenes, ${data.targetDurationMs}ms (${data.timingStatus})`;
}
if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  try { console.log(await validateFiles(process.argv.slice(2))); }
  catch (error) { console.error(`Invalid: ${error.message}`); process.exitCode = 1; }
}
