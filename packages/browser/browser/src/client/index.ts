/**
 * Browser half for `@hy-sde-org/dsh-browser`: registers the Agentic browser
 * settings page, backed by the Host settings form for the `browser` row. The
 * DSH client module system serves this bundle through the package's
 * `dsh.client` manifest and `./client` export.
 */

import { createElement } from 'react'
import {
  BrowserSettingsPage,
  type BrowserSettingsConfig,
  type ConfigForm,
} from './settings-page.tsx'

/** Host Loader row id declared by `cordis.patch.yml`; settings forms use this entry id. */
const ROW_ID = 'browser'
/** Settings section id used by Settings navigation and the Plugins page row claim. */
const SECTION_ID = 'browser'

interface SlotsService {
  inject(name: string, callback: () => () => void): () => void
  register(
    options: {
      name: 'settings.section'
      id: string
      order?: number
      label?: string | (() => string)
    },
    component: unknown,
  ): () => void
}

interface ConfigFormsService {
  get<T>(entryId: string): ConfigForm<T>
}

interface ClientContext {
  slots: SlotsService
  configForms: ConfigFormsService
  effect(fn: () => unknown, key?: string): unknown
}

/** Required browser services: slot registration and the shared config-form mirror. */
export const inject = ['slots', 'configForms']

/**
 * Register the plugin's settings page. `ctx.slots.inject` waits for the
 * Settings shell to declare `settings.section`; the registration also leaves
 * when the plugin row is disabled or the page is replaced.
 * @param ctx - client plugin context.
 */
export function apply(ctx: ClientContext): void {
  const form = ctx.configForms.get<BrowserSettingsConfig>(ROW_ID)
  const Surface = (_props: Record<string, unknown>) => createElement(BrowserSettingsPage, { form })
  ctx.effect(() => ctx.slots.inject('settings.section', () => ctx.slots.register({
    name: 'settings.section',
    id: SECTION_ID,
    order: 61,
    label: () => 'Browser',
  }, Surface)), 'browser: settings page')
}
