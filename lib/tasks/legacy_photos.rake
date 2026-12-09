namespace :shouter do
  desc "Import saved Paperclip originals from the directory in LEGACY_PHOTO_ROOT"
  task import_photos: :environment do
    root = Pathname.new(ENV.fetch("LEGACY_PHOTO_ROOT")).realpath
    public_root = Rails.public_path.realpath
    abort "Use a directory outside public/." if root == public_root || root.to_s.start_with?("#{public_root}/")

    imported = 0
    skipped = 0
    PhotoShout.where.not(image_file_name: [ nil, "" ]).find_each do |photo|
      next if photo.image.attached?

      name = photo.image_file_name
      partition = format("%09d", photo.id).scan(/.{3}/)
      path = root.join(*partition, "original", name)
      unless name == File.basename(name) && path.file? && path.realpath.to_s.start_with?("#{root}/") &&
          path.size <= PhotoShout::MAX_BYTES
        warn "Skipped photo shout #{photo.id}: missing or invalid original"
        skipped += 1
        next
      end

      path.open("rb") do |file|
        mime = PhotoShout.allowed_content_type(file)
        if mime
          photo.image.attach(io: file, filename: name, content_type: mime, identify: false)
          imported += 1
        else
          warn "Skipped photo shout #{photo.id}: unsupported image type"
          skipped += 1
        end
      end
    end

    puts "Imported #{imported} photo(s); skipped #{skipped}."
  end
end
