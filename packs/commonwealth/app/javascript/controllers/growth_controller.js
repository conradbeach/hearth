import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const AWAY = 5 * 60 * 1000
const LONGEST_WAIT = 30 * 24 * 60 * 60

// Counts a civilization's amounts up between requests, and shows what they can pay for and how long until they can pay
// for the rest. The server works out each amount's polynomial (Commonwealth::Growth) and checks every purchase; this only
// evaluates them.
export default class extends Controller {
  static targets = ["amount", "rate", "number", "price", "build", "discover", "unlock", "dot"]
  static values = { state: Object }

  connect() {
    this.handleVisibilityChange = this.handleVisibilityChange.bind(this)
    document.addEventListener("visibilitychange", this.handleVisibilityChange)
    this.timer = setInterval(() => this.render(), 100)
  }

  disconnect() {
    document.removeEventListener("visibilitychange", this.handleVisibilityChange)
    clearInterval(this.timer)
  }

  stateValueChanged() {
    this.receivedAt = Date.now()
    this.refreshing = false
    this.render()
  }

  // Coming back after a while shows what happened while away.
  handleVisibilityChange() {
    if (document.visibilityState === "hidden") {
      this.hiddenAt = Date.now()
    } else if (Date.now() - this.hiddenAt > AWAY) {
      this.refresh()
    }
  }

  refresh() {
    if (this.refreshing) return
    this.refreshing = true
    Turbo.visit(window.location.href, { action: "replace" })
  }

  render() {
    this.now = this.stateValue.elapsed + (Date.now() - this.receivedAt) / 1000

    this.numberTargets.forEach((element) => write(element, format(Number(element.dataset.value))))
    this.amountTargets.forEach((element) => write(element, format(this.amount(element.dataset.key))))
    this.rateTargets.forEach((element) => write(element, formatRate(this.rate(element.dataset.key))))
    this.priceTargets.forEach((element) => element.classList.toggle("cw-short", this.affordable(cost(element)) < 1))
    this.buildTargets.forEach((form) => this.renderBuild(form))
    this.discoverTargets.forEach((form) => this.renderDiscover(form))
    this.dotTargets.forEach((dot) => {
      dot.hidden = !JSON.parse(dot.dataset.costs).some((cost) => this.affordable(cost) >= 1)
    })
    if (this.unlockTargets.some((element) => this.affordable(cost(element)) >= 1)) this.refresh()
  }

  // Shows the buttons that build different numbers: one, a quarter of what's affordable, and all of it.
  renderBuild(form) {
    const affordable = this.affordable(cost(form), Number(form.dataset.priceGrowth))
    const counts = { one: 1, quarter: Math.floor(affordable / 4), all: affordable }
    form.querySelectorAll("button").forEach((button) => {
      const count = counts[button.value]
      write(button, `+${format(count)}`)
      button.hidden = button.value !== "one" && (count <= 1 || (button.value === "quarter" && count === affordable))
      button.disabled = affordable < 1
    })
    this.renderWait(form, affordable)
  }

  renderDiscover(form) {
    const affordable = this.affordable(cost(form))
    form.querySelector("button").disabled = affordable < 1
    this.renderWait(form, affordable)
  }

  renderWait(form, affordable) {
    write(form.querySelector(".cw-wait"), affordable < 1 ? waitText(this.secondsUntil(cost(form))) : "")
  }

  // How many can be paid for when each costs `priceGrowth` times the last (see Commonwealth::Building#affordable).
  affordable(cost, priceGrowth = 1) {
    const ratio = Math.min(...Object.entries(cost).map(([key, needed]) => this.amount(key) / needed))
    if (priceGrowth === 1) return Math.floor(ratio)
    return Math.floor(Number((Math.log(1 + ratio * (priceGrowth - 1)) / Math.log(priceGrowth)).toFixed(9)))
  }

  // Amounts only ever grow, so the moment they're enough can be found by halving.
  secondsUntil(cost) {
    const enough = (wait) => Object.entries(cost).every(([key, needed]) => this.amount(key, this.now + wait) >= needed)
    if (!enough(LONGEST_WAIT)) return Infinity

    let [tooSoon, soonEnough] = [0, LONGEST_WAIT]
    while (soonEnough - tooSoon > 0.5) {
      const middle = (tooSoon + soonEnough) / 2
      if (enough(middle)) soonEnough = middle
      else tooSoon = middle
    }
    return soonEnough
  }

  amount(key, seconds = this.now) {
    return this.stateValue.curves[key].reduceRight((sum, coefficient) => sum * seconds + coefficient, 0)
  }

  rate(key) {
    return this.stateValue.curves[key]
      .map((coefficient, power) => coefficient * power)
      .slice(1)
      .reduceRight((sum, coefficient) => sum * this.now + coefficient, 0)
  }
}

const cost = (element) => JSON.parse(element.dataset.cost)

const write = (element, text) => {
  if (element.textContent !== text) element.textContent = text
}

// Rounds down, so nothing looks affordable before it is: 999.9 is "999" and 12,390 is "12.3K". Intl has no letters past
// trillions, so a quadrillion is "1Qa", as other incremental games write it.
const compact = new Intl.NumberFormat("en", { notation: "compact", maximumSignificantDigits: 3, roundingMode: "floor" })
const LARGE = [[1e33, "Dc"], [1e30, "No"], [1e27, "Oc"], [1e24, "Sp"], [1e21, "Sx"], [1e18, "Qi"], [1e15, "Qa"]]
const format = (number) => {
  if (number < 1000) return String(Math.floor(number))
  const [size, letters] = LARGE.find(([size]) => number >= size) || [1, ""]
  return compact.format(number / size) + letters
}
// Small rates keep two decimals, so that one more meetinghouse shows, and slow ones are by the minute or hour: 0.0044 a
// second is "+15.8/hr".
const formatRate = (perSecond) => {
  if (perSecond === 0) return ""
  const [rate, unit] =
    perSecond >= 0.1 ? [perSecond, "s"] : perSecond >= 0.01 ? [perSecond * 60, "min"] : [perSecond * 3600, "hr"]
  return `+${rate < 100 ? Number(rate.toFixed(rate < 10 ? 2 : 1)) : format(rate)}/${unit}`
}

const waitText = (seconds) => {
  if (seconds === Infinity) return "Not yet"
  if (seconds < 60) return `in ${Math.ceil(seconds)}s`
  if (seconds < 3600) return `in ${Math.ceil(seconds / 60)}m`
  if (seconds < 86400) return `in ${Math.floor(seconds / 3600)}h ${Math.floor((seconds % 3600) / 60)}m`
  return `in ${Math.round(seconds / 86400)}d`
}
