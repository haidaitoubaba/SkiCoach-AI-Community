export const rates = [10,15,20,24,25,30,50,60]
export function sampleRate(request,source) {
  if(!rates.includes(request))throw new RangeError('Invalid sample rate')
  // Adapt only to a recognizable source cadence. PTS checks still reject
  // duplicate frames in variable-rate material.
  if(request>30 && (!Number.isFinite(source)||source<31))return sampleRate(30,source)
  return rates.find(r=>r<request && Math.abs(source-r)<.23) ?? request
}

// Without a graphics processor to lean on, read half as many samples so a
// phone finishes a 40-second clip in about a minute. Safari's engine always
// runs on the processor (see engine.js).
export function defaultRate() {
  const ua = globalThis.navigator?.userAgent ?? ''
  const webkit = /AppleWebKit/.test(ua) && !/Chrome|Chromium|Edg\/|Android/.test(ua)
  return webkit || !globalThis.navigator?.gpu ? 15 : 30
}
