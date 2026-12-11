// GitHub star count, fetched once per build (each deploy refreshes it).
// A failed request only hides the number; it never fails the build.
export interface Data {
  stars: number | null
}

declare const data: Data
export { data }

export default {
  async load(): Promise<Data> {
    try {
      const res = await fetch('https://api.github.com/repos/jeffreytse/zsh-vi-mode', {
        headers: { Accept: 'application/vnd.github+json' },
        signal: AbortSignal.timeout(5000),
      })
      if (!res.ok) return { stars: null }
      const repo = (await res.json()) as { stargazers_count?: number }
      return { stars: repo.stargazers_count ?? null }
    } catch {
      return { stars: null }
    }
  },
}
