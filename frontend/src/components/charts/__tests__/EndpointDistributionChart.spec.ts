import { flushPromises, mount } from '@vue/test-utils'
import { describe, expect, it, vi } from 'vitest'
import { ref } from 'vue'
import type * as VueI18n from 'vue-i18n'
import { getUserBreakdown } from '@/api/admin/dashboard'
import EndpointDistributionChart from '../EndpointDistributionChart.vue'

vi.mock('@/api/admin/dashboard', () => ({ getUserBreakdown: vi.fn() }))
vi.mock('vue-chartjs', () => ({ Doughnut: { template: '<canvas />' } }))
vi.mock('vue-i18n', async (importOriginal) => ({
  ...await importOriginal<typeof VueI18n>(),
  useI18n: () => ({ locale: ref('ru'), t: (key: string) => key })
}))

const endpointStats = [
  { endpoint: '/v1/responses', requests: 2, total_tokens: 80, actual_cost: 34.21, cost: 49, account_cost: 65.18 },
  { endpoint: '/v1/messages', requests: 1, total_tokens: 15, actual_cost: 1, cost: 1.5, account_cost: 2 }
]

function mountChart() {
  return mount(EndpointDistributionChart, { props: { endpointStats } })
}

const emptyResult = { users: [], start_date: '2026-12-01', end_date: '2026-12-02' }

describe('EndpointDistributionChart', () => {
  it('displays the account cost with one currency symbol and Russian separators', () => {
    const wrapper = mountChart()
    expect(wrapper.findAll('tbody > tr')[0].findAll('td')[4].text()).toBe('65,18 $')
    wrapper.unmount()
  })

  it('distinguishes a failed breakdown from a successful empty retry', async () => {
    vi.mocked(getUserBreakdown).mockRejectedValueOnce(new Error('offline')).mockResolvedValueOnce(emptyResult)
    const wrapper = mountChart()
    await wrapper.get('tbody > tr').trigger('click')
    await flushPromises()
    expect(wrapper.text()).toContain('common.failedToLoadData')
    expect(wrapper.text()).not.toContain('admin.dashboard.noDataAvailable')

    await wrapper.get('tbody > tr').trigger('click')
    await wrapper.get('tbody > tr').trigger('click')
    await flushPromises()
    expect(wrapper.text()).toContain('admin.dashboard.noDataAvailable')
    expect(wrapper.text()).not.toContain('common.failedToLoadData')
    wrapper.unmount()
  })

  it('keeps the active row result when an older request fails later', async () => {
    let rejectOld!: (reason: Error) => void
    const oldRequest = new Promise<typeof emptyResult>((_, reject) => { rejectOld = reject })
    vi.mocked(getUserBreakdown).mockReturnValueOnce(oldRequest).mockResolvedValueOnce(emptyResult)
    const wrapper = mountChart()
    await wrapper.get('tbody > tr').trigger('click')
    await wrapper.findAll('tbody > tr').at(-1)?.trigger('click')
    await flushPromises()
    rejectOld(new Error('offline'))
    await flushPromises()
    expect(wrapper.text()).toContain('admin.dashboard.noDataAvailable')
    expect(wrapper.text()).not.toContain('common.failedToLoadData')
    wrapper.unmount()
  })
})
