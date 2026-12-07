import { onMounted, onBeforeUnmount, ref } from 'vue'

export function useLazyMount(rootMargin = '200px 0px') {
  const el = ref(null)
  const visible = ref(false)
  let observer

  onMounted(() => {
    if (!el.value || typeof IntersectionObserver === 'undefined') {
      visible.value = true
      return
    }
    observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            visible.value = true
            observer.disconnect()
            break
          }
        }
      },
      { rootMargin, threshold: 0.01 },
    )
    observer.observe(el.value)
  })

  onBeforeUnmount(() => {
    if (observer) observer.disconnect()
  })

  return { el, visible }
}
