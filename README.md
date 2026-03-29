# simple_form_plus

An extension gem for [heartcombo/simple_form](https://github.com/heartcombo/simple_form) that adds
modern inputs and helpers for Rails apps using **Bootstrap 5**, **Hotwire (Stimulus)**, and **Active Storage**.

Fully backwards-compatible — your existing `simple_form` usage is unchanged. This gem layers on top
via Simple Form's official extension points (`custom_inputs_namespaces`, `on_load` hooks).

## What's added

| Feature | Description |
|---|---|
| `:calendar` | Date / time picker via stimulus-flatpickr |
| `:currency` | Bootstrap input-group with currency symbol |
| `:slug` | Auto-generated URL slug from a source field |
| `:tags` | Tag tokenisation input via Stimulus |
| `:toggle` | Bootstrap 5 form-switch checkbox |
| `:uploader` | Drag-and-drop upload via Dropzone + Active Storage |
| `f.step` | Multi-step wizard form builder |
| `simple_modal` | Bootstrap 5 modal helpers |
| `simple_form_steps_progress` | Step progress bar / dots / numbered indicators |
| `simple_form_steps_nav` | Clickable step navigation tabs |

---

## Installation

Add to your Gemfile alongside `simple_form`:

```ruby
gem 'simple_form'
gem 'simple_form_plus', github: 'konada/simple_form_plus'
```

```console
bundle install
```

No generator changes needed. The Railtie registers everything automatically on boot.

---

## Prerequisites & JavaScript setup

### Importmap (default Rails 7 & 8)

```console
./bin/importmap pin dropzone
./bin/importmap pin flatpickr
```

### npm / esbuild / Vite

```console
npm install dropzone flatpickr
```

### stimulus-flatpickr gem (optional)

If you prefer a ready-made Stimulus controller for flatpickr:

```ruby
# Gemfile
gem 'stimulus-flatpickr'
```

```console
bundle install && rails stimulus_flatpickr:install
```

### Required Stimulus controllers

| Input | `data-controller` | Where to get it |
|---|---|---|
| `:uploader` | `dropzone` | [stimulus-dropzone](https://github.com/josefarias/stimulus_dropzone) or write your own |
| `:calendar` | `flatpickr` | `stimulus-flatpickr` gem, or write your own |
| `:tags` | `tags` | See minimal example below |
| `:slug` | `slug` | See minimal example below |

#### Minimal `tags` controller

```js
// app/javascript/controllers/tags_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "hidden", "list"]

  add(event) {
    if (event.key !== "Enter" && event.key !== ",") return
    event.preventDefault()
    const value = this.inputTarget.value.trim()
    if (!value) return
    const current = this.hiddenTarget.value
    this.hiddenTarget.value = current ? `${current},${value}` : value
    this.inputTarget.value = ""
    const badge = document.createElement("span")
    badge.className = "badge bg-secondary me-1"
    badge.textContent = value
    this.listTarget.appendChild(badge)
  }
}
```

#### Minimal `slug` controller

```js
// app/javascript/controllers/slug_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "slug"]

  generate() {
    this.slugTarget.value = this.sourceTarget.value
      .toLowerCase().trim()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "")
  }
}
```

---

## Inputs

### `:calendar` — Date / time picker

```erb
<%= f.input :published_at, as: :calendar %>
<%= f.input :event_date,   as: :calendar,
      flatpickr_enable_time: true,
      flatpickr_date_format: "Y-m-d H:i",
      flatpickr_min_date:    Date.today.iso8601 %>
```

Any `flatpickr_*` option is forwarded as a `data-flatpickr-*` attribute.

| Option | Default | Description |
|---|---|---|
| `flatpickr_mode` | `"single"` | `"single"`, `"multiple"`, `"range"`, `"time"` |
| `flatpickr_date_format` | `"Y-m-d"` | Date format string |
| `flatpickr_enable_time` | `false` | Show time picker |
| `flatpickr_min_date` | — | Minimum selectable date |
| `flatpickr_max_date` | — | Maximum selectable date |
| `flatpickr_inline` | `false` | Always-open inline picker |
| `show_icon` | `true` | Show calendar icon button |
| `clear_button` | `false` | Show clear button |

---

### `:currency` — Currency input

```erb
<%= f.input :price,  as: :currency %>
<%= f.input :amount, as: :currency, currency_symbol: "€", show_currency: true %>
```

| Option | Default | Description |
|---|---|---|
| `currency_symbol` | `"$"` | Symbol displayed in prefix |
| `show_currency` | `false` | Append currency code (e.g. `USD`) |
| `currency_code` | `"USD"` | Code shown when `show_currency: true` |

---

### `:slug` — Auto-generated URL slug

```erb
<%= f.input :slug, as: :slug %>
<%= f.input :slug, as: :slug, slug_source: :name, slug_prefix: "/articles/" %>
```

The source field is resolved in order: explicit `slug_source` → `:title` → `:name`.

| Option | Default | Description |
|---|---|---|
| `slug_source` | auto | Attribute to generate slug from |
| `slug_prefix` | — | Static prefix shown before the field |
| `slug_separator` | `"-"` | Word separator |
| `allow_edit` | `false` | Make field editable (read-only by default) |
| `slug_max_length` | — | Maximum slug length |

---

### `:tags` — Tags input

```erb
<%= f.input :tag_list, as: :tags %>
<%= f.input :keywords, as: :tags,
      tags_max: 10,
      tags_suggestions: %w[ruby rails hotwire] %>
```

| Option | Default | Description |
|---|---|---|
| `tags_delimiter` | `","` | Separator between stored tags |
| `tags_max` | — | Maximum number of tags |
| `tags_min_chars` | `1` | Minimum characters before a tag is accepted |
| `tags_allow_custom` | `true` | Allow values not in suggestions list |
| `tags_enforce_list` | `false` | Restrict to suggestions only |
| `tags_suggestions` | — | Array of suggested tag strings |

---

### `:toggle` — Bootstrap switch

```erb
<%= f.input :active,                 as: :toggle %>
<%= f.input :notifications_enabled,  as: :toggle, size: :lg, reverse: true %>
```

| Option | Default | Description |
|---|---|---|
| `size` | — | `:sm` or `:lg` adds `form-switch-sm/lg` class |
| `reverse` | `false` | Puts label before switch via `form-check-reverse` |

---

### `:uploader` — Drag-and-drop file upload

```erb
<%= f.input :cover_image,  as: :uploader %>
<%= f.input :attachments,  as: :uploader,
      drop_zone: true,
      multiple: true,
      max_files: 5,
      accepted_files: "image/*",
      max_file_size: 10 %>
```

| Option | Default | Description |
|---|---|---|
| `drop_zone` | `true` | Wrap in a Dropzone container |
| `multiple` | `false` | Allow multiple file selection |
| `max_files` | `1` | Max files (Dropzone option) |
| `accepted_files` | — | MIME type filter |
| `max_file_size` | — | Max size in MB |
| `direct_upload` | `true` | Use Active Storage DirectUpload |
| `preview` | `true` | Show file preview area |

---

## Multi-step wizard forms

`f.step` wraps content in step containers driven by a `data-controller="form-steps"` Stimulus
controller. All steps live in one `<form>` — no routing changes needed.

### Basic usage

```erb
<%= simple_form_for @article, html: { data: { controller: "form-steps" } } do |f| %>

  <%= f.step 1, title: "Basic Info" do |s| %>
    <%= s.input :title %>
    <%= s.input :category_id, as: :select, collection: Category.all %>
    <%= s.step_actions %>
  <% end %>

  <%= f.step 2, title: "Content" do |s| %>
    <%= s.input :body, as: :text %>
    <%= s.step_actions %>
  <% end %>

  <%= f.step 3, title: "Publish", last: true do |s| %>
    <%= s.input :published_at, as: :calendar %>
    <%= s.step_actions %>
  <% end %>

<% end %>
```

### `f.step` options

| Option | Description |
|---|---|
| `title:` | Optional heading rendered above the step |
| `description:` | Optional sub-heading |
| `last: true` | Final step — renders a Submit button instead of Next |

### `s.step_actions` options

| Option | Default | Description |
|---|---|---|
| `next_label` | `"Next"` | Next button label |
| `back_label` | `"Back"` | Back button label |
| `submit_label` | `"Submit"` | Submit button label (last step) |
| `next_class` | `"btn btn-primary"` | CSS class for Next / Submit |
| `back_class` | `"btn btn-secondary"` | CSS class for Back |
| `skip_back` | `true` on step 1 | Hide the Back button |

### Progress indicators

```erb
<%# Bootstrap progress bar %>
<%= simple_form_steps_progress total: 3, current: @step %>

<%# Dot indicators %>
<%= simple_form_steps_progress steps: ["Info", "Content", "Publish"], current: @step, style: :dots %>

<%# Numbered circles with labels %>
<%= simple_form_steps_progress steps: ["Info", "Content", "Publish"], current: @step, style: :numbered %>

<%# Clickable nav tabs %>
<%= simple_form_steps_nav steps: ["Info", "Content", "Publish"], current: @step %>
```

---

## Modal helpers

```erb
<%# Place once per page, e.g. at the bottom of the layout %>
<%= simple_modal id: "confirm-delete", title: "Confirm Deletion" do %>
  <p>Are you sure?</p>
  <%= modal_footer do %>
    <%= modal_dismiss "Cancel", class: "btn btn-secondary" %>
    <%= button_to "Delete", @resource, method: :delete, class: "btn btn-danger" %>
  <% end %>
<% end %>

<%# Trigger button anywhere on the page %>
<%= modal_trigger "Delete", target: "#confirm-delete", class: "btn btn-danger" %>
```

### `simple_modal` options

| Option | Default | Description |
|---|---|---|
| `id:` | required | Modal element id (also the trigger target) |
| `title:` | — | Modal header title |
| `size:` | — | `:sm`, `:lg`, `:xl` |
| `centered:` | `false` | Vertically center the dialog |
| `scrollable:` | `false` | Scrollable modal body |
| `closable:` | `true` | Show × close button in header |
| `fullscreen:` | `false` | `true` or breakpoint (`:sm`, `:md`, `:lg`, `:xl`, `:xxl`) |
| `backdrop:` | — | `false` (no backdrop) or `"static"` (no dismiss on click) |

---

## Running tests

```console
cd simple_form_plus_gem
bundle install
bundle exec rspec
```

---

## License

MIT
