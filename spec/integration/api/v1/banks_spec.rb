require 'swagger_helper'

RSpec.describe 'API V1 Banks', type: :request do
  path '/api/v1/banks' do
    post 'Crea un banco con sucursales' do
      tags 'Banks'
      consumes 'application/json'
      parameter name: :bank, in: :body, schema: {
        type: :object,
        properties: {
          bank: {
            type: :object,
            properties: {
              name: { type: :string },
              branches_attributes: {
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    address: { type: :string },
                    latitude: { type: :number, format: :float },
                    longitude: { type: :number, format: :float }
                  },
                  required: %w[address latitude longitude]
                }
              }
            },
            required: ['name']
          }
        }
      }

      response '201', 'Banco creado' do
        let(:bank) do
          {
            bank: {
              name: "Interbank",
              branches_attributes: [
                {
                  address: "Av. Javier Prado 456, San Isidro",
                  latitude: -12.0922,
                  longitude: -77.0465
                }
              ]
            }
          }
        end

        schema type: :object,
          properties: {
            id: { type: :integer },
            name: { type: :string },
            branches: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: { type: :integer },
                  address: { type: :string },
                  latitude: { type: :number, format: :float },
                  longitude: { type: :number, format: :float }
                }
              }
            }
          },
          required: %w[id name branches]

        example 'application/json', :created_example, {
          id: 2,
          name: "Interbank",
          branches: [
            {
              id: 1,
              address: "Av. Javier Prado 456, San Isidro",
              latitude: -12.0922,
              longitude: -77.0465
            }
          ]
        }

        run_test!
      end

      response '422', 'Datos inválidos' do
        let(:bank) { { bank: { name: "" } } }

        schema type: :object,
          properties: {
            errors: { type: :array, items: { type: :string } }
          },
          required: ['message']

        example 'application/json', :invalid_example, {
          message: ["Name can't be blank"]
        }

        run_test!
      end
    end
  end

  path '/api/v1/banks/{id}' do
    get 'Obtiene un banco por ID' do
      tags 'Banks'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer

      response '200', 'Banco encontrado' do
        let(:id) { Bank.create!(name: "BCP").id }

        schema type: :object,
          properties: {
            id: { type: :integer },
            name: { type: :string },
            branches: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: { type: :integer },
                  address: { type: :string },
                  latitude: { type: :number, format: :float },
                  longitude: { type: :number, format: :float }
                }
              }
            }
          },
          required: %w[id name branches]

        example 'application/json', :success_example, {
          id: 1,
          name: "BCP",
          branches: [
            {
              id: 10,
              address: "Av. Arequipa 789, Lima",
              latitude: -12.0689,
              longitude: -77.0337
            }
          ]
        }

        run_test!
      end

      response '404', 'Banco no encontrado' do
        let(:id) { 999 }

        schema type: :object,
          properties: {
            message: { type: :string }
          },
          required: ['message']

        example 'application/json', :not_found_example, {
          message: "Banco no encontrado"
        }

        run_test!
      end
    end
  end


  path '/api/v1/banks/{id}/nearest' do
    get 'Encuentra la sucursal más cercana de un banco' do
      tags 'Banks'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer
      parameter name: :lat, in: :query, type: :number, required: true
      parameter name: :lng, in: :query, type: :number, required: true

      response '200', 'Banco más cercano retornado' do
        let!(:bank) { Bank.create!(name: "Banco de la Nación") }
        let!(:branch) do
          bank.branches.create!(address: "Av. Abancay 123", latitude: -12.0464, longitude: -77.0428)
        end
        let(:id) { bank.id }
        let(:lat) { -12.05 }
        let(:lng) { -77.04 }

        schema type: :object,
          properties: {
            bank: {
              type: :object,
              properties: {
                id: { type: :integer },
                name: { type: :string }
              },
              required: %w[id name]
            },
            nearest_branch: {
              type: :object,
              properties: {
                id: { type: :integer },
                address: { type: :string },
                latitude: { type: :number, format: :float },
                longitude: { type: :number, format: :float }
              },
              required: %w[id address latitude longitude]
            },
            distance_km: { type: :number, format: :float }
          },
          required: %w[bank nearest_branch distance_km]

        example 'application/json', :nearest_example, {
          bank: { id: 1, name: "Banco de la Nación" },
          nearest_branch: {
            id: 5,
            address: "Av. Abancay 123",
            latitude: -12.0464,
            longitude: -77.0428
          },
          distance_km: 0.5
        }

        run_test!
      end

      response '400', 'Parámetros faltantes' do
        let(:id) { Bank.create!(name: "BN").id }
        let(:lat) { nil }
        let(:lng) { nil }

        schema type: :object,
          properties: {
            message: { type: :string }
          },
          required: ['message']

        example 'application/json', :bad_request_example, {
          message: "Faltan parámetros lat y lng"
        }

        run_test!
      end

      response '404', 'No hay sucursales registradas' do
        let(:id) { Bank.create!(name: "BN").id }
        let(:lat) { -12.05 }
        let(:lng) { -77.04 }

        schema type: :object,
          properties: {
            message: { type: :string }
          },
          required: ['message']

        example 'application/json', :no_branches_example, {
          message: "No hay sucursales registradas para este banco"
        }

        run_test!
      end
    end
  end
end
