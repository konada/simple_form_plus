# frozen_string_literal: true
module SimpleFormPlus
  module Inputs
    # UploaderInput generates a Dropzone.js + Active Storage compatible file upload field.
    #
    # Designed to work with the `dropzone` Stimulus controller pattern used alongside
    # the `dropzone` JS library and Rails Active Storage DirectUpload.
    #
    # Usage:
    #   f.input :attachment, as: :uploader
    #   f.input :documents, as: :uploader, multiple: true, max_files: 5, max_size: 10
    #   f.input :avatar, as: :uploader, accept: "image/*", drop_zone: true, preview: true
    #
    # Options:
    #   multiple:         allow multiple file selection (default: false)
    #   accept:           comma-separated MIME types or extensions (e.g. "image/*,.pdf")
    #   max_files:        maximum number of files (default: nil = unlimited)
    #   max_size:         maximum file size in MB (default: nil = unlimited)
    #   drop_zone:        show drag-and-drop zone wrapper (default: true)
    #   preview:          show file preview area (default: true)
    #   drop_zone_text:   custom text shown in the drop zone
    #   direct_upload:    enable Active Storage direct upload (default: true when AS present)
    #   direct_upload_url: override the direct upload URL
    #   clickable:        allow clicking to open file browser (default: true)
    #
    class UploaderInput < SimpleForm::Inputs::FileInput
      def input(wrapper_options = nil)
        merged_input_options = merge_wrapper_options(input_html_options, wrapper_options)
        apply_uploader_options!(merged_input_options)

        file_field = @builder.file_field(attribute_name, merged_input_options)
        drop_zone? ? build_dropzone_wrapper(file_field) : file_field
      end

      private

      def apply_uploader_options!(opts)
        opts[:multiple] = true if multiple?
        opts[:accept]   = options[:accept] if options[:accept]
        opts[:class]    = (Array(opts[:class]) + ["uploader-file-input"]).join(" ")

        if direct_upload?
          upload_url = direct_upload_url
          opts[:data] = (opts.fetch(:data, {}) || {}).merge(direct_upload_url: upload_url).compact if upload_url
        end
      end

      def build_dropzone_wrapper(file_field)
        container_data = {
          controller:                    "dropzone",
          dropzone_max_files_value:      options[:max_files],
          dropzone_max_file_size_value:  options[:max_size],
          dropzone_accepted_files_value: options[:accept],
          dropzone_clickable_value:      options.fetch(:clickable, true)
        }.compact

        template.content_tag(:div, class: "uploader-container", data: container_data) do
          parts = "".html_safe
          parts += build_drop_zone_label
          parts += file_field
          parts += build_preview_area if preview?
          parts
        end
      end

      def build_drop_zone_label
        text = options[:drop_zone_text] ||
               I18n.t("simple_form.uploader.drop_zone_text",
                      default: "Drag & drop files here, or click to browse")

        template.content_tag(:div, class: "uploader-drop-zone-label") do
          upload_icon + template.content_tag(:span, text)
        end
      end

      def build_preview_area
        template.content_tag(:div, class: "dropzone-previews", data: { dropzone_target: "previews" }) do
          build_preview_template
        end
      end

      def build_preview_template
        template.content_tag(:div, class: "dz-preview dz-file-preview", data: { dropzone_target: "preview" }) do
          parts = "".html_safe
          parts += template.content_tag(:div, class: "dz-image") do
            template.tag.img(data: { dz_thumbnail: true }, alt: "preview")
          end
          parts += template.content_tag(:div, class: "dz-details") do
            template.content_tag(:span, "", class: "dz-filename", data: { dz_name: true })
          end
          parts += template.content_tag(:div, class: "dz-progress") do
            template.content_tag(:span, "", class: "dz-upload", data: { dz_uploadprogress: true })
          end
          parts += template.content_tag(:button, "&times;".html_safe,
                     type: "button", class: "dz-remove btn-close",
                     data: { dz_remove: true },
                     aria: { label: "Remove file" })
          parts
        end
      end

      def upload_icon
        <<~SVG.html_safe
          <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" fill="currentColor"
               class="uploader-icon" viewBox="0 0 16 16" aria-hidden="true">
            <path d="M.5 9.9a.5.5 0 0 1 .5.5v2.5a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-2.5a.5.5 0 0 1 1 0v2.5a2 2 0 0 1-2 2H2a2 2 0 0 1-2-2v-2.5a.5.5 0 0 1 .5-.5z"/>
            <path d="M7.646 1.146a.5.5 0 0 1 .708 0l3 3a.5.5 0 0 1-.708.708L8.5 2.707V11.5a.5.5 0 0 1-1 0V2.707L5.354 4.854a.5.5 0 1 1-.708-.708l3-3z"/>
          </svg>
        SVG
      end

      def multiple?
        options.fetch(:multiple, false)
      end

      def preview?
        options.fetch(:preview, true)
      end

      def drop_zone?
        options.fetch(:drop_zone, true)
      end

      def direct_upload?
        options.fetch(:direct_upload, defined?(ActiveStorage))
      end

      def direct_upload_url
        return unless direct_upload?
        options[:direct_upload_url] || (
          template.respond_to?(:rails_direct_uploads_url) ? template.rails_direct_uploads_url : nil
        )
      end
    end
  end
end
