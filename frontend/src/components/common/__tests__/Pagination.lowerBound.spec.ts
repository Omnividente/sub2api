import { mount } from '@vue/test-utils'
import { createI18n } from 'vue-i18n'
import { describe, expect, it } from 'vitest'

import en from '@/i18n/locales/en/dashboard'
import ru from '@/i18n/locales/ru/dashboard'
import zh from '@/i18n/locales/zh/dashboard'
import Pagination from '../Pagination.vue'

describe('Pagination localized totals', () => {
  it.each([
    {
      locale: 'ru',
      pagination: ru.pagination,
      mobileLowerBound: 'Страница 1, всего не менее 2',
      desktopLowerBound: 'Показано 1–20, всего не менее 21',
      mobileExact: 'Страница 1 из 2',
      desktopExact: 'Показано 1–20 из 21',
    },
    {
      locale: 'en',
      pagination: en.pagination,
      mobileLowerBound: 'Page 1 of at least 2',
      desktopLowerBound: 'Showing 1 to 20 of at least 21 results',
      mobileExact: 'Page 1 of 2',
      desktopExact: 'Showing 1 to 20 of 21 results',
    },
    {
      locale: 'zh',
      pagination: zh.pagination,
      mobileLowerBound: '第 1 页，至少 2 页',
      desktopLowerBound: '显示第 1 至 20 项，至少 21 项',
      mobileExact: '第 1 / 2 页',
      desktopExact: '显示第 1 至 20 项，共 21 项',
    },
  ])('renders lower-bound and exact totals in $locale', async ({
    locale, pagination, mobileLowerBound, desktopLowerBound, mobileExact, desktopExact,
  }) => {
    const i18n = createI18n({ legacy: false, locale, messages: { [locale]: { pagination } } })
    const wrapper = mount(Pagination, {
      props: { total: 21, totalIsLowerBound: true, page: 1, pageSize: 20, showPageSizeSelector: false },
      global: { plugins: [i18n], stubs: ['Icon', 'Select'] },
    })

    expect(wrapper.text()).toContain(mobileLowerBound)
    expect(wrapper.get('p').text()).toBe(desktopLowerBound)

    await wrapper.get('nav button:last-child').trigger('click')
    expect(wrapper.emitted('update:page')).toEqual([[2]])

    await wrapper.setProps({ totalIsLowerBound: false })

    expect(wrapper.text()).toContain(mobileExact)
    expect(wrapper.get('p').text()).toBe(desktopExact)
    expect(wrapper.text()).not.toContain(desktopLowerBound)
    wrapper.unmount()
  })
})
