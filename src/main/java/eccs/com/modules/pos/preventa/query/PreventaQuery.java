package eccs.com.modules.pos.preventa.query;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import eccs.com.modules.pos.preventa.entity.PreventaEntity;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Repository
public interface PreventaQuery extends JpaRepository<PreventaEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_get_precios_pizzas(:idSucursal, :id_tipo_pedido, :id_producto)", nativeQuery = true)
    List<Map<String, Object>> getPreciosPizzas(
        @Param("idSucursal")     Integer idSucursal,
        @Param("id_tipo_pedido") Integer id_tipo_pedido,
        @Param("id_producto") Integer id_producto
    );

    @Query(value = "SELECT * FROM \"pos\".fn_get_data_ingredientes_produccion_info(:idSucursal, :id_venta, :id_especialidad )", nativeQuery = true)
    List<Map<String, Object>> getDataIngredientesProduccionInfo(
        @Param("idSucursal") Integer idSucursal,
        @Param("id_venta") Integer id_venta,
        @Param("id_especialidad") Integer id_especialidad
    );

    @Query(value = "SELECT * FROM \"pos\".fn_get_eliminar_ingrediente_preventa(:idSucursal, :idVenta, :idEspecialidad)", nativeQuery = true)
    List<Map<String, Object>> eliminarIngredientePreventa(
        @Param("idSucursal") Integer idSucursal,
        @Param("idVenta") Integer idVenta,
        @Param("idEspecialidad") Integer idEspecialidad
    );

    @Query(value = "SELECT * FROM \"pos\".fn_update_tipo_venta(:idSucursal, :idVenta, :idTipoPedido)", nativeQuery = true)
    List<Map<String, Object>> updateTipoVenta(
        @Param("idSucursal") Integer idSucursal,
        @Param("idVenta") Integer idVenta,
        @Param("idTipoPedido") Integer idTipoPedido
    );

    @Query(value = "SELECT * FROM \"pos\".fn_update_producto_imagen(:idProducto, :idSucursal, :imagen)", nativeQuery = true)
    List<Map<String, Object>> updateProductoImagen(
        @Param("idProducto") Integer idProducto,
        @Param("idSucursal") Integer idSucursal,
        @Param("imagen") String imagen
    );

    @Query(value = "SELECT * FROM \"pos\".fn_update_precio_imagen(:idPrecio, :idSucursal, :imagen)", nativeQuery = true)
    List<Map<String, Object>> updatePrecioImagen(
        @Param("idPrecio") Integer idPrecio,
        @Param("idSucursal") Integer idSucursal,
        @Param("imagen") String imagen
    );

    // @Transactional: la función modifica la venta; sin esto Spring Data la corre en solo lectura.
    @Transactional
    @Query(value = "SELECT * FROM \"pos\".fn_agregar_datos_pedido_plataforma(:idVenta, :codigoPedidoPlataforma, :nombreClientePlataforma, :clienteTelefonoPlataforma)", nativeQuery = true)
    List<Map<String, Object>> updateCodigoPedido(
        @Param("idVenta") Integer idVenta,
        @Param("codigoPedidoPlataforma") String codigoPedidoPlataforma,
        @Param("nombreClientePlataforma") String nombreClientePlataforma,
        @Param("clienteTelefonoPlataforma") Long clienteTelefonoPlataforma
    );

    @Query(value = "SELECT * FROM \"pos\".fn_get_datos_pedido_plataforma(:id)", nativeQuery = true)
    List<Map<String, Object>> getDatosPedidoPlataforma(@Param("id") Integer id);

    @Transactional
    @Query(value = "SELECT * FROM \"pos\".fn_update_fecha_entrega(:id, :fechaEntrega)", nativeQuery = true)
    List<Map<String, Object>> updateFechaEntrega(
        @Param("id") Integer id,
        @Param("fechaEntrega") LocalDateTime fechaEntrega
    );

    @Query(value = "SELECT * FROM \"pos\".fn_get_fecha_entrega(:id)", nativeQuery = true)
    List<Map<String, Object>> getFechaEntrega(@Param("id") Integer id);
}
