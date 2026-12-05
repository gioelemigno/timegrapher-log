/// The reading after 24 h is due this long after the wind.
const recheckDelay = Duration(hours: 24);

DateTime recheckDue(DateTime windAt) => windAt.add(recheckDelay);
