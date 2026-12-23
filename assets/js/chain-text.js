// The chains of narrators listed on the name and narrator pages show the first words of their hadith; opening
// "Whole hadith" (a <details class="chain-more" data-src="/kafi/…/">) loads the whole text from the hadith's own
// page, its words linked to their roots as there. If loading fails, a link to the hadith is shown instead.
document.addEventListener('toggle', async (event) => {
  const details = event.target;
  if (!(details instanceof HTMLDetailsElement) || !details.matches('.chain-more')) return;

  details.closest('.chain-text')?.classList.toggle('expanded', details.open);
  if (!details.open || details.dataset.state) return;

  details.dataset.state = 'loading';
  try {
    const response = await fetch(details.dataset.src);
    if (!response.ok) throw new Error(`HTTP ${response.status}`);

    const page = new DOMParser().parseFromString(await response.text(), 'text/html');
    const lines = [...page.querySelectorAll('.hadith-text .text-line:not(.isnad)')];
    if (lines.length === 0) throw new Error('no text on the hadith page');

    // the lines one after another, a space between them as on the hadith's page
    details.querySelector('.chain-full').replaceChildren(...lines.flatMap((line, index) => {
      line.removeAttribute('id'); // the ids belong to the hadith's page
      return index === 0 ? [document.adoptNode(line)] : [' ', document.adoptNode(line)];
    }));
    details.dataset.state = 'loaded';
  } catch (error) {
    console.warn('Could not load the whole hadith:', error);
    const link = Object.assign(document.createElement('a'), { href: details.dataset.src, className: 'ui-link', textContent: 'Read the whole hadith →' });
    details.querySelector('.chain-full').replaceChildren(link);
    delete details.dataset.state; // opening again retries
  }
}, true); // toggle does not bubble: listen while it is captured
