// @ts-check
// kind — what DECISIONS.md says the deliverable is. The unit cases for kindFrom: the first word of
// the Deliverable line wins, then the wording of the line, then the command's own flags.

import assert from 'node:assert/strict';
import { kindFrom } from './lib/kind.mjs';

const cases = [
	[{ decisions: '- Deliverable: a game' }, { kind: 'game', from: 'word' }],
	[{ decisions: '- Deliverable: **film**' }, { kind: 'film', from: 'word' }],
	[{ decisions: 'Deliverable: the loop of a street' }, { kind: 'loop', from: 'word' }],
	[{ decisions: 'Deliverable: one character, four views, idle.gif' }, { kind: 'character', from: 'word' }],
	[{ decisions: 'Deliverable: a turnaround sheet' }, { kind: 'character', from: 'line' }],
	[{ decisions: 'Deliverable: a platformer level with one playable character' }, { kind: 'game', from: 'line' }],
	[{ decisions: 'Deliverable: a HUD menu screen' }, { kind: 'ui', from: 'line' }],
	[{ decisions: 'Deliverable: a poster' }, { kind: 'still', from: 'word' }],
	[{ decisions: 'no deliverable line here' }, { kind: 'still', from: 'default' }],
	[{ decisions: 'Deliverable: 3 screens wide' }, { kind: 'still', from: 'default' }],
	[{ decisions: '', hud: true }, { kind: 'ui', from: 'flags' }],
	[{ decisions: '', input: true }, { kind: 'game', from: 'flags' }],
];

let failed = 0;
for (const [input, want] of cases) {
	const got = kindFrom(input);
	try {
		assert.deepEqual(got, want);
	} catch {
		failed++;
		console.error(`kindFrom(${JSON.stringify(input.decisions || input)}): got ${JSON.stringify(got)}, want ${JSON.stringify(want)}`);
	}
}
if (failed) process.exit(1);
console.log(`kind: ${cases.length} cases passed`);
