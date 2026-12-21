package eccs.com.modules.pos.promociones.service;

import eccs.com.core.dtos.ResponseDto;
import eccs.com.core.dtos.SucursalDto;
import eccs.com.core.middleware.JsonParserMiddleware;
import eccs.com.modules.pos.promociones.dto.InsertarPromocionVentaRequestDto;
import eccs.com.modules.pos.promociones.dto.UpdatePromocionImagenRequestDto;
import eccs.com.modules.pos.promociones.query.VentaPromocionQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class VentaPromocionServiceImpl implements VentaPromocionService {

    private final VentaPromocionQuery ventaPromocionQuery;
    private final JsonParserMiddleware jsonParserMiddleware;

    @Override
    public ResponseDto<Object> getPromocionesDisponibles(SucursalDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                ventaPromocionQuery.getPromocionesDisponibles(request.getId_sucursal())
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - POS - PROMOCIONES");
            response.setMensaje("Catálogo de promociones.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - POS - PROMOCIONES");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> updatePromocionImagen(UpdatePromocionImagenRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                ventaPromocionQuery.updatePromocionImagen(
                    request.getId_promocion(),
                    request.getId_sucursal(),
                    request.getImagen()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - POS - PROMOCIONES");
            response.setMensaje("Imagen de la promoción actualizada.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - POS - PROMOCIONES");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }

    @Override
    public ResponseDto<Object> insertarPromocionVentaInfo(InsertarPromocionVentaRequestDto request) {
        ResponseDto<Object> response = new ResponseDto<>();
        try {
            Object result = jsonParserMiddleware.parseFunction(
                ventaPromocionQuery.insertarPromocionVentaInfo(
                    request.getId_sucursal(),
                    request.getId_venta(),
                    request.getId_promocion(),
                    request.getId_empleado()
                )
            );
            response.setSuccess(true);
            response.setTitulo("ECCS - POS - PROMOCIONES");
            response.setMensaje("Promoción agregada al detalle de la venta.");
            response.setResponse(result);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setTitulo("ECCS - POS - PROMOCIONES");
            response.setMensaje("Error: " + e.getMessage());
            response.setResponse(null);
        }
        return response;
    }
}
