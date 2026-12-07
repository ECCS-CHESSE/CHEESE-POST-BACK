package eccs.com.modules.controlventas.comprobanteventa.query;

import eccs.com.modules.controlventas.comprobanteventa.entity.ComprobanteVentaEntity;
import java.time.LocalDateTime;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

@Repository
public interface ComprobanteVentaQuery extends JpaRepository<ComprobanteVentaEntity, Long> {

    @Modifying
    @Transactional
    @Query(value = """
        UPDATE eccs_comprobante_venta
        SET uuid = :uuid,
            fecha_timbrado = :fechaTimbrado,
            sellocfd = :selloCfd,
            sellosat = :selloSat,
            cadena_certificado_sat = :cadenaCertificadoSat,
            xml_cfdi = :xmlCfdi
        WHERE id = :id
        """, nativeQuery = true)
    int actualizarDatosTimbrado(
        @Param("id") Long id,
        @Param("uuid") String uuid,
        @Param("fechaTimbrado") LocalDateTime fechaTimbrado,
        @Param("selloCfd") String selloCfd,
        @Param("selloSat") String selloSat,
        @Param("cadenaCertificadoSat") String cadenaCertificadoSat,
        @Param("xmlCfdi") String xmlCfdi
    );

    @Query(value = "SELECT * FROM \"controlventas\".fn_create_comprobante_venta(:idSucursal, :idEmpleado, :idCliente, :idTipoComprobante)", nativeQuery = true)
    List<Map<String, Object>> createComprobanteVenta(
        @Param("idSucursal")         Integer idSucursal,
        @Param("idCliente")          Integer idCliente,
        @Param("idEmpleado")         Integer idEmpleado,
        @Param("idTipoComprobante") Integer idTipoComprobante
    );
  
    @Query(value = "SELECT * FROM \"pos\".fn_get_data_comprobante_ventas_info(:idSucursal, :idComprobante )", nativeQuery = true)
    List<Map<String, Object>> getDataDetalle(
        @Param("idSucursal")         Integer idSucursal,
        @Param("idComprobante")         Integer idComprobante
    );
 
    @Query(value = "SELECT * FROM \"pos\".fn_eliminar_producto_comprobante_ventas_info(:idSucursal, :id )", nativeQuery = true)
    List<Map<String, Object>> getEliminarProducto(
        @Param("idSucursal")         Integer idSucursal,
        @Param("id")         Integer id
    );

    @Query(value = "SELECT * FROM \"controlventas\".fn_get_data_comprobante_ventas(:idSucursal, :idComprobante )", nativeQuery = true)
    List<Map<String, Object>> getData(
        @Param("idSucursal")         Integer idSucursal,
        @Param("idComprobante")         Integer idComprobante
    );

    @Query(value = "SELECT * FROM \"pos\".fn_agregar_eccs_productos_pizzas_venta(:id_producto, :idSucursal, :idVenta, :idEmpleado, :precio, :tamano, :productoDescripcion, :id_precio)", nativeQuery = true)
    List<Map<String, Object>> agregarProducto(
        @Param("id_producto")          Integer id_producto,
        @Param("idSucursal")           Integer idSucursal,
        @Param("idVenta")              Integer idVenta,
        @Param("idEmpleado")           Integer idEmpleado,
        @Param("precio")               Double precio,
        @Param("tamano")               String tamano,
        @Param("productoDescripcion")  String productoDescripcion,
        @Param("id_precio")           Integer id_precio
    );

    @Query(value = "SELECT * FROM \"controlventas\".fn_cancelar_comprobante_ventas(:idSucursal, :id)", nativeQuery = true)
    List<Map<String, Object>> cancelarComprobanteVenta(
        @Param("idSucursal") Integer idSucursal,
        @Param("id")         Integer id
    );

    @Query(value = "SELECT * FROM \"controlventas\".fn_update_eccs_cliente_comprobante_venta(:id, :idCliente)", nativeQuery = true)
    List<Map<String, Object>> updateClienteComprobanteVenta(
        @Param("id")        Integer id,
        @Param("idCliente") Integer idCliente
    );

    @Query(value = "SELECT * FROM \"controlventas\".fn_item_aumenta(:idVenta, :idCantidad)", nativeQuery = true)
    List<Map<String, Object>> itemAumenta(
        @Param("idVenta")    Integer idVenta,
        @Param("idCantidad") Integer idCantidad
    );

    @Query(value = "SELECT * FROM \"controlventas\".fn_upd_venta_por_pagar(:idSucursal, :id, :idEmpleado)", nativeQuery = true)
    List<Map<String, Object>> confirmarVenta(
        @Param("idSucursal")  Integer idSucursal,
        @Param("id")          Integer id,
        @Param("idEmpleado")  Integer idEmpleado
    );

    @Query(value = "SELECT * FROM \"controlventas\".fn_eccs_compobante_cancelar(:idSucursal, :idVenta)", nativeQuery = true)
    List<Map<String, Object>> eccsCancelarComprobante(
        @Param("idSucursal") Integer idSucursal,
        @Param("idVenta")    Integer idVenta
    );

}
