# Reset admin password
admin = User.find_by(email: "admin@indiegamestore.com")
if admin
  admin.password = "admin123"
  admin.password_confirmation = "admin123"
  admin.save!
  puts "Admin password reset successfully!"
else
  puts "Admin user not found!"
end
