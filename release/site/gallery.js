function selectPhotos(items, query) {
  const term = query.trim().toLowerCase();
  return items.filter(item => item.title.toLowerCase().includes(term));
}
if (typeof module !== 'undefined') module.exports = selectPhotos;
