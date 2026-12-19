import type { Category } from '@/types/api'

export interface CategoryOption extends Category {
  depth: number
  path: string
}

export function flattenCategories(categories: Category[]): CategoryOption[] {
  const childrenByParent = new Map<number | null, Category[]>()

  for (const category of categories) {
    const siblings = childrenByParent.get(category.parent_id) ?? []
    siblings.push(category)
    childrenByParent.set(category.parent_id, siblings)
  }

  const result: CategoryOption[] = []
  const visited = new Set<number>()

  function appendChildren(parentId: number | null, parentPath: string, depth: number) {
    for (const category of childrenByParent.get(parentId) ?? []) {
      if (visited.has(category.id)) continue

      visited.add(category.id)
      const path = parentPath ? `${parentPath} / ${category.name}` : category.name
      result.push({ ...category, depth, path })
      appendChildren(category.id, path, depth + 1)
    }
  }

  appendChildren(null, '', 0)
  return result
}
