import { ref, shallowRef } from 'vue'
import { getUserBreakdown, type UserBreakdownParams } from '@/api/admin/dashboard'
import type { UserBreakdownItem } from '@/types'

export function useUserBreakdown() {
  const expandedKey = ref<string | null>(null)
  const breakdownItems = shallowRef<UserBreakdownItem[] | null>(null)
  const breakdownLoading = ref(false)
  let requestId = 0

  async function toggleUserBreakdown(key: string, params: UserBreakdownParams) {
    const id = ++requestId
    if (expandedKey.value === key) {
      expandedKey.value = null
      breakdownLoading.value = false
      return
    }

    expandedKey.value = key
    breakdownItems.value = null
    breakdownLoading.value = true
    try {
      const { users } = await getUserBreakdown(params)
      if (id === requestId) breakdownItems.value = users ?? []
    } catch {
      if (id === requestId) breakdownItems.value = null
    } finally {
      if (id === requestId) breakdownLoading.value = false
    }
  }

  return { expandedKey, breakdownItems, breakdownLoading, toggleUserBreakdown }
}
