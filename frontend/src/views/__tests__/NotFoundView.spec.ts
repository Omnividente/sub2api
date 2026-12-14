import { describe, expect, it, vi } from 'vitest'
import { mount, RouterLinkStub } from '@vue/test-utils'
import NotFoundView from '../NotFoundView.vue'

const app = vi.hoisted(() => ({ contactInfo: '' }))
vi.mock('@/stores', () => ({ useAppStore: () => app }))
vi.mock('vue-router', () => ({ useRouter: () => ({ back: vi.fn() }) }))
vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (key: string) => key }) }))

function mountPage(contactInfo: string) {
  app.contactInfo = contactInfo
  return mount(NotFoundView, { global: { stubs: { Icon: true, RouterLink: RouterLinkStub } } })
}

describe('404 support link', () => {
  it.each(['', '#', 'javascript:void(0)', 'support@example.com'])('omits a non-web contact (%s)', contact => {
    const wrapper = mountPage(contact)
    expect(wrapper.find('a[href]').exists()).toBe(false)
    expect(wrapper.text()).not.toContain('errors.needHelp')
  })

  it('links to the configured support page', () => {
    const url = 'https://example.com/support'
    const wrapper = mountPage(url)
    expect(wrapper.get('a[href]').attributes('href')).toBe(url)
    expect(wrapper.get('a[href]').text()).toBe('common.contactSupport')
  })
})
