# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

bcp = Bank.create!(name: "BCP")
interbank = Bank.create!(name: "Interbank")
nacion = Bank.create!(name: "Banco de la Nación")

bcp.branches.create!(address: "Av. Arequipa 789, Lima", latitude: -12.0689, longitude: -77.0337)
bcp.branches.create!(address: "Av. Larco 123, Miraflores", latitude: -12.1250, longitude: -77.0300)

interbank.branches.create!(address: "Av. Javier Prado 456, San Isidro", latitude: -12.0922,
                           longitude: -77.0465)
interbank.branches.create!(address: "Av. Universitaria 1200, San Miguel", latitude: -12.0732,
                           longitude: -77.0956)

nacion.branches.create!(address: "Av. Abancay 123, Cercado de Lima", latitude: -12.0464,
                        longitude: -77.0428)
nacion.branches.create!(address: "Av. Próceres 200, San Juan de Lurigancho", latitude: -12.0060,
                        longitude: -76.9990)
