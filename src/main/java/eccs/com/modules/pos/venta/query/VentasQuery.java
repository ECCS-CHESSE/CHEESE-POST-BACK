package eccs.com.modules.pos.venta.query;

import eccs.com.modules.controlventas.cortes.entity.CortesEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public interface VentasQuery extends JpaRepository<CortesEntity, Long> {


    @Query(value = "SELECT * FROM \"pos\".fn_create_comprobante_venta(:id_eccs_sucursal, :id_eccs_cliente, :id_eccs_empleado, :id_eccs_tipo_pedido)", nativeQuery = true)
    List<Map<String, Object>> getCrearVenta(
        @Param("id_eccs_sucursal") Integer id_eccs_sucursal,
        @Param("id_eccs_cliente") Integer id_eccs_cliente,
        @Param("id_eccs_empleado") Integer id_eccs_empleado,
        @Param("id_eccs_tipo_pedido") Integer id_eccs_tipo_pedido
    );
  
    @Query(value = "SELECT * FROM \"controlventas\".fn_get_data_comprobante_ventas(:id_eccs_sucursal, :id)", nativeQuery = true)
    List<Map<String, Object>> getDataVenta(
        @Param("id_eccs_sucursal") Integer id_eccs_sucursal,
        @Param("id") Integer id
    );

    @Query(value = "SELECT * FROM \"pos\".fn_get_precio_arma_tu_pizza_resumen(:id_sucursal, :id_venta, :id_pc, :id_tamano)", nativeQuery = true)
    List<Map<String, Object>> getPrecioArmaTuPizzaResumen(
        @Param("id_sucursal") Integer id_sucursal,
        @Param("id_venta") Integer id_venta,
        @Param("id_pc") Integer id_pc,
        @Param("id_tamano") Integer id_tamano
    );

    @Query(value = "SELECT * FROM \"pos\".fn_insertar_en_comprobante_venta_info(:id_sucursal, :id_venta, :id_pc, :tamano, :id_empleado)", nativeQuery = true)
    List<Map<String, Object>> insertarComprobanteVentaInfo(
        @Param("id_sucursal") Integer id_sucursal,
        @Param("id_venta") Integer id_venta,
        @Param("id_pc") Integer id_pc,
        @Param("tamano") Integer tamano,
        @Param("id_empleado") Integer id_empleado
    );

    @Query(value = "SELECT * FROM \"pos\".fn_actualizar_comentario_orden_produccion(:id_sucursal, :id_venta, :id_pc, :comentario)", nativeQuery = true)
    List<Map<String, Object>> actualizarComentarioOrdenProduccion(
        @Param("id_sucursal") Integer id_sucursal,
        @Param("id_venta") Integer id_venta,
        @Param("id_pc") Integer id_pc,
        @Param("comentario") String comentario
    );

    @Query(value = "select id, descripcion, id_eccs_plataforma as id_pedido " +
                   "from public.eccs_tipo_pedido " +
                   "where id_eccs_sucursal = :id_eccs_sucursal " +
                   "and id_eccs_plataforma in (1,2,3,4) " +
                   "and activo is true " +
                   "and is_preventa is true " +
                   "order by descripcion", nativeQuery = true)
    List<Map<String, Object>> getLstTiposVenta(
        @Param("id_eccs_sucursal") Integer id_eccs_sucursal
    );

}
