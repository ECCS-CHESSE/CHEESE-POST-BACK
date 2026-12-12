package eccs.com.modules.pos.catalogocortes.query;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import eccs.com.modules.pos.catalogocortes.entity.CatalogoCortesEntity;

import java.util.List;
import java.util.Map;

@Repository
public interface CatalogoCortesQuery extends JpaRepository<CatalogoCortesEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_get_catalogo_cortes(:idSucursal)", nativeQuery = true)
    List<Map<String, Object>> getCatalogoCortes(@Param("idSucursal") Integer idSucursal);
}
