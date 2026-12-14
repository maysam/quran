// "Report a problem with this page": sends the page address and an optional note to relay.codehospital.com
(() => {
  const reportSection = document.getElementById('report-problem');
  if (!reportSection || !('showModal' in HTMLDialogElement.prototype)) return;

  const openButton = reportSection.querySelector('.report-problem-open');
  const reportDialog = reportSection.querySelector('.report-problem-dialog');
  const reportForm = reportSection.querySelector('.report-problem-form');
  const noteField = reportForm.elements.note;
  const statusMessage = reportSection.querySelector('.report-problem-status');
  const closeButton = reportSection.querySelector('.report-problem-close');
  const sendButton = reportSection.querySelector('.report-problem-send');
  const requestTimeoutMilliseconds = 15000;
  let reportWasSent = false;

  // Arabic addresses are percent-encoded; show them as text (a malformed address stays as it is)
  const readablePageAddress = () => {
    try {
      return decodeURI(location.href);
    } catch {
      return location.href;
    }
  };

  const buildReportText = (note) => [
    'Quran website: problem reported',
    `Page: ${document.title}`,
    `Address: ${readablePageAddress()}`,
    note && `Note: ${note}`
  ].filter(Boolean).join('\n').slice(0, 2000); // the relay accepts up to 2,000 characters

  // A form-encoded body needs no CORS preflight; the JSON reply tells whether the relay accepted the report
  const sendReport = async (note) => {
    const response = await fetch(reportSection.dataset.callbackUrl, {
      method: 'POST',
      headers: { Accept: 'application/json' },
      body: new URLSearchParams({ text: buildReportText(note) }),
      signal: AbortSignal.timeout(requestTimeoutMilliseconds)
    });
    if (response.status === 429) throw new Error('Too many reports at once. Please wait a moment and try again.');
    if (!response.ok) throw new Error('The report could not be sent. Please try again later.');
  };

  openButton.addEventListener('click', () => {
    if (reportWasSent) {
      reportWasSent = false;
      reportForm.reset();
      statusMessage.textContent = '';
      sendButton.hidden = false;
      noteField.disabled = false;
      closeButton.textContent = 'Cancel';
    }
    reportDialog.showModal();
  });

  closeButton.addEventListener('click', () => reportDialog.close());

  reportForm.addEventListener('submit', async (submitEvent) => {
    submitEvent.preventDefault();
    if (sendButton.disabled) return;
    sendButton.disabled = true;
    statusMessage.classList.remove('is-error');
    statusMessage.textContent = 'Sending…';
    try {
      await sendReport(noteField.value.trim());
      reportWasSent = true;
      statusMessage.textContent = 'Thank you, your report was sent.';
      noteField.disabled = true;
      closeButton.textContent = 'Close';
      closeButton.focus();
      sendButton.hidden = true;
    } catch (error) {
      statusMessage.classList.add('is-error');
      // fetch itself fails with a TypeError (offline) or a DOMException (timeout), whose texts are not for readers
      statusMessage.textContent = error instanceof TypeError || error instanceof DOMException
        ? 'The report could not be sent. Please check your connection and try again.'
        : error.message;
    } finally {
      sendButton.disabled = false;
    }
  });

  reportSection.hidden = false;
})();
