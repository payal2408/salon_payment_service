module Api
  module V1
    class InvoicesController < ApplicationController
      # GET /api/v1/invoices/:id
      def show
        invoice = Invoice.find_by(id: params[:id])
        return render_error('Invoice not found', :not_found) unless invoice

        unless current_user_role == 'admin' || invoice.payment.customer_id == current_user_id
          return render_error('Forbidden', :forbidden)
        end

        render json: { invoice: serialize(invoice) }
      end

      private

      def serialize(invoice)
        {
          id: invoice.id,
          payment_id: invoice.payment_id,
          invoice_number: invoice.invoice_number,
          line_items: invoice.line_items,
          subtotal: invoice.subtotal.to_s,
          tax: invoice.tax.to_s,
          total: invoice.total.to_s,
          issued_at: invoice.issued_at,
          created_at: invoice.created_at
        }
      end
    end
  end
end
