package hu.targykor.vizsgaremek.repository;

import hu.targykor.vizsgaremek.model.Categorie;
import jakarta.persistence.EntityManager;
import jakarta.persistence.ParameterMode;
import jakarta.persistence.StoredProcedureQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@RequiredArgsConstructor
public class CategorieProcedureRepository {
    private final EntityManager entityManager;

    public Categorie createCategorie(String name) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("createCategory", Categorie.class);

        query.registerStoredProcedureParameter(1, String.class, ParameterMode.IN);

        query.setParameter(1, name);

        List<Categorie> result = query.getResultList();
        return result.get(0);
    }

    public List<Categorie> getAllCategorie() {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("getAllCategory", Categorie.class);
        return query.getResultList();
    }

    public Optional<Categorie> getCategorieById(Integer id) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("getCategoryById", Categorie.class);
        query.registerStoredProcedureParameter(1, Integer.class, ParameterMode.IN);
        query.setParameter(1, id);

        List<Categorie> result = query.getResultList();
        return result.stream().findFirst();
    }

    public Optional<Categorie> updateCategorie(Integer id, String name) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("updateCategory", Categorie.class);

        query.registerStoredProcedureParameter(1, Integer.class, ParameterMode.IN);
        query.registerStoredProcedureParameter(2, String.class, ParameterMode.IN);

        query.setParameter(1, id);
        query.setParameter(2, name);

        List<Categorie> result = query.getResultList();
        return result.stream().findFirst();
    }

    public void softDeleteCategory(Integer id) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("softDeleteCategory", Categorie.class);

        query.registerStoredProcedureParameter(1, Integer.class, ParameterMode.IN);
        query.setParameter(1, id);

        query.execute();
    }

    public Optional<Categorie> getCategorieByName(String name) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("getCategorieByName", Categorie.class);
        query.registerStoredProcedureParameter(1, String.class, ParameterMode.IN);
        query.setParameter(1, name);

        List<Categorie> result = query.getResultList();
        return result.stream().findFirst();
    }

    public boolean existsByName(String name) {
        return getCategorieByName(name).isPresent();
    }
}
