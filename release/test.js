const test = require('node:test');
const assert = require('node:assert/strict');
const select = require('./site/gallery.js');
const photos = [{title:'Pacific sunset'}, {title:'Forest'}];
test('empty search returns all',()=>assert.deepEqual(select(photos,'  '),photos));
test('ignores case and spaces',()=>assert.deepEqual(select(photos,' SUN '),[photos[0]]));
test('missing caption returns no cards',()=>assert.deepEqual(select(photos,'lake'),[]));
test('release includes gallery and script',()=>{
 const html = require('node:fs').readFileSync(__dirname+'/site/index.html','utf8');
 assert.match(html,/PhotoShare/); assert.match(html,/src="gallery.js"/);
 assert.match(html,/__VERSION__/);
});
