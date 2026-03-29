# frozen_string_literal: true
module SimpleFormPlus
  module Helpers
    # ModalHelper provides view helpers for building Bootstrap 5 modal dialogs,
    # supporting multiple independent modals per page with trigger buttons and
    # optional form integration.
    #
    # Helpers:
    #   simple_modal    — renders a complete Bootstrap 5 modal container
    #   modal_trigger   — renders a button/link that opens a modal
    #   modal_dismiss   — renders a button that closes the current modal
    #   modal_footer    — renders a styled modal footer wrapper
    #
    module ModalHelper
      # Renders a Bootstrap 5 modal dialog.
      #
      # Usage:
      #   <%= simple_modal id: "confirm-delete", title: "Confirm Delete" do %>
      #     <p>Are you sure you want to delete this record?</p>
      #     <%= modal_footer do %>
      #       <%= modal_dismiss "Cancel", class: "btn btn-secondary" %>
      #       <%= link_to "Delete", record_path(@record), method: :delete, class: "btn btn-danger" %>
      #     <% end %>
      #   <% end %>
      #
      # Options:
      #   id:         (required) unique DOM id
      #   title:      header title text (omit to render no header)
      #   size:       :sm, :lg, :xl (default: nil = normal)
      #   closable:   show × close button in header (default: true)
      #   scrollable: enable scrollable modal body (default: false)
      #   centered:   vertically center modal (default: false)
      #   fullscreen: fullscreen breakpoint, e.g. true or :sm, :md, :lg (default: false)
      #   backdrop:   false or "static" — false hides backdrop, "static" prevents click-to-close
      #   data:       additional data attributes on the modal element
      #
      def simple_modal(options = {}, &block)
        raise ArgumentError, "simple_modal requires an :id option" unless options[:id]

        id         = options[:id]
        title      = options[:title]
        size       = options[:size]
        closable   = options.fetch(:closable, true)
        scrollable = options.fetch(:scrollable, false)
        centered   = options.fetch(:centered, false)
        fullscreen = options.fetch(:fullscreen, false)
        backdrop   = options[:backdrop]
        extra_data = options.fetch(:data, {})

        modal_data = extra_data.merge(bs_backdrop: backdrop&.to_s).compact
        modal_data.delete(:bs_backdrop) if modal_data[:bs_backdrop].nil?

        modal_attrs = {
          class:    "modal fade",
          id:       id,
          tabindex: -1,
          role:     "dialog",
          aria:     { labelledby: "#{id}-title", hidden: true },
          data:     modal_data
        }

        dialog_classes = ["modal-dialog"]
        dialog_classes << "modal-#{size}" if size
        dialog_classes << "modal-dialog-scrollable" if scrollable
        dialog_classes << "modal-dialog-centered" if centered
        dialog_classes << fullscreen_class(fullscreen) if fullscreen

        content_tag(:div, modal_attrs) do
          content_tag(:div, class: dialog_classes.join(" "), role: "document") do
            content_tag(:div, class: "modal-content") do
              parts = "".html_safe
              parts += build_modal_header(id, title, closable) if title || closable
              parts += content_tag(:div, class: "modal-body", &block)
              parts
            end
          end
        end
      end

      # Renders a button or link that triggers a Bootstrap 5 modal.
      #
      # Usage:
      #   <%= modal_trigger "Open Details", target: "#details-modal", class: "btn btn-primary" %>
      #   <%= modal_trigger target: "#confirm-modal", tag: :a, href: "#" do %>
      #     <strong>Confirm action</strong>
      #   <% end %>
      #
      # Options:
      #   target:   (required) CSS selector for the modal to open (e.g. "#my-modal")
      #   tag:      :button or :a (default: :button)
      #   class:    CSS classes
      #   data:     additional data attributes
      #
      def modal_trigger(label = nil, options = {}, &block)
        options, label = label, nil if label.is_a?(Hash)
        raise ArgumentError, "modal_trigger requires a :target option" unless options[:target]

        tag_type = options.delete(:tag) || :button
        target   = options.delete(:target)

        options[:data] = (options[:data] || {}).merge(
          bs_toggle: "modal",
          bs_target: target
        )
        options[:type] = "button" if tag_type == :button && !options.key?(:type)

        block ? content_tag(tag_type, options, &block) : content_tag(tag_type, label, options)
      end

      # Renders a button that dismisses (closes) the current modal.
      #
      # Usage:
      #   <%= modal_dismiss "Cancel", class: "btn btn-secondary" %>
      #   <%= modal_dismiss %>  # defaults to "Close"
      #
      def modal_dismiss(label = nil, options = {})
        label ||= I18n.t("simple_form.modal.close", default: "Close")
        options[:type]  = "button"
        options[:data]  = (options[:data] || {}).merge(bs_dismiss: "modal")
        options[:aria]  ||= {}
        content_tag(:button, label, options)
      end

      # Renders a Bootstrap 5 modal-footer wrapper.
      #
      # Usage:
      #   <%= modal_footer do %>
      #     <%= modal_dismiss "Cancel", class: "btn btn-secondary" %>
      #     <%= submit_tag "Save", class: "btn btn-primary" %>
      #   <% end %>
      #
      def modal_footer(options = {}, &block)
        css = (Array(options[:class]) + ["modal-footer"]).join(" ")
        content_tag(:div, options.merge(class: css), &block)
      end

      private

      def build_modal_header(id, title, closable)
        content_tag(:div, class: "modal-header") do
          parts = "".html_safe
          parts += content_tag(:h5, title, class: "modal-title", id: "#{id}-title") if title
          if closable
            parts += content_tag(:button, "",
                       type:  "button",
                       class: "btn-close",
                       data:  { bs_dismiss: "modal" },
                       aria:  { label: I18n.t("simple_form.modal.close", default: "Close") })
          end
          parts
        end
      end

      def fullscreen_class(fullscreen)
        return "modal-fullscreen" if fullscreen == true
        "modal-fullscreen-#{fullscreen}-down"
      end
    end
  end
end
