import { afterEach, expect, it } from 'vitest'
import { enableAutoUnmount, mount } from '@vue/test-utils'
import { nextTick } from 'vue'
import { i18n, loadLocaleMessages } from '@/i18n'
import MonitorAvailabilityRow from '@/components/user/monitor/MonitorAvailabilityRow.vue'
import MonitorHero from '@/components/user/monitor/MonitorHero.vue'

const originalLocale = i18n.global.locale.value
enableAutoUnmount(afterEach)
afterEach(() => { i18n.global.locale.value = originalLocale })

it('keeps the active sort label and translates the action to restore server order', async () => {
  await Promise.all([loadLocaleMessages('ru'), loadLocaleMessages('en')])
  i18n.global.locale.value = 'ru'
  const wrapper = mount(MonitorHero, {
    props: { overallStatus: 'operational', intervalSeconds: 60, window: '7d', sortByAvailability: false, loading: false },
    global: { plugins: [i18n], stubs: { Icon: true } }
  })
  const toggle = wrapper.get('button[aria-pressed]')
  expect(toggle.text()).toBe('По доступности за 24 часа')
  expect(toggle.attributes('title')).toBe('По доступности за 24 часа')
  await toggle.trigger('click')
  expect(wrapper.emitted('update:sortByAvailability')).toEqual([[true]])
  await wrapper.setProps({ sortByAvailability: true })
  expect(toggle.attributes('title')).toBe('Вернуть исходный порядок')
  expect(toggle.attributes('aria-pressed')).toBe('true')
  i18n.global.locale.value = 'en'
  await nextTick()
  expect(toggle.attributes('title')).toBe('Restore default order')
})

it('labels the 24-hour sample separately from the selected period, including no sample', async () => {
  await loadLocaleMessages('ru')
  i18n.global.locale.value = 'ru'
  const row = mount(MonitorAvailabilityRow, {
    props: { windowLabel: '7 дней', value: 95, availability24h: null },
    global: { plugins: [i18n] }
  })
  expect(row.text()).toContain('7 дней')
  expect(row.text()).toMatch(/За 24 часа\s*-/)
  await row.setProps({ availability24h: 0 })
  expect(row.text()).toMatch(/За 24 часа\s*0/)
})
