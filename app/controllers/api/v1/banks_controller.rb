module Api
  module V1
    class BanksController < ApplicationController
      before_action :set_bank, only: [:show, :nearest]

      def show
        render json: BankBlueprint.render(@bank, view: :normal)
      end

      def create
        bank = Bank.new(bank_params)
        if bank.save
          render json: BankBlueprint.render(bank, view: :normal), status: :created
        else
          render json: { message: bank.errors.full_messages }, status: :unprocessable_content
        end
      end

      def nearest
        lat, lng = params[:lat], params[:lng]
        if lat.blank? || lng.blank?
          return render json: { message: "Faltan parámetros lat/lng" },
                        status: :bad_request
        end

        nearest_branch = @bank.branches.near([lat, lng], 50, units: :km).first
        unless nearest_branch
          return render json: { message: "No hay sucursales registradas para este banco" },
                        status: :not_found
        end

        distance = nearest_branch.distance_to([lat, lng])

        if distance > 10
          Rails.logger.warn(
            "Sucursal más cercana del banco #{@bank.name} está a #{distance.round(2)} km (mayor a 10km)."
          )
        end

        render json: {
          bank: BankBlueprint.render_as_hash(@bank),
          nearest_branch: BranchBlueprint.render_as_hash(nearest_branch),
          distance_km: distance.round(2)
        }
      end

      private

      def set_bank
        @bank = Bank.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { message: "Banco no encontrado" }, status: :not_found
      end

      def bank_params
        params.require(:bank).permit(
          :name,
          branches_attributes: [:address, :latitude, :longitude]
        )
      end
    end
  end
end
