package hu.targykor.vizsgaremek.service;

import hu.targykor.vizsgaremek.dto.request.CreateCategorieRequest;
import hu.targykor.vizsgaremek.dto.request.CreateUserRequest;
import hu.targykor.vizsgaremek.dto.request.UpdateCategorieRequest;
import hu.targykor.vizsgaremek.dto.request.UpdateUserRequest;
import hu.targykor.vizsgaremek.dto.response.CategorieResponse;
import hu.targykor.vizsgaremek.dto.response.UserResponse;
import hu.targykor.vizsgaremek.exception.EmailAlreadyExistsException;
import hu.targykor.vizsgaremek.exception.NameAlreadyExistsException;
import hu.targykor.vizsgaremek.exception.ResourceNotFoundException;
import hu.targykor.vizsgaremek.exception.UsernameAlreadyExistsException;
import hu.targykor.vizsgaremek.model.Categorie;
import hu.targykor.vizsgaremek.model.User;
import hu.targykor.vizsgaremek.repository.CategorieProcedureRepository;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CategorieService {

    private final CategorieProcedureRepository categorieProcedureRepository;

    private CategorieResponse toResponseDto(Categorie categorie){
        return CategorieResponse.builder()
                .id(categorie.getId())
                .name(categorie.getName())
                .createdAt(categorie.getCreatedAt())
                .updatedAt(categorie.getUpdatedAt())
                .build();
    }

    @Transactional
    public CategorieResponse createCategory(CreateCategorieRequest request) {
        if(categorieProcedureRepository.existsByName(request.getName())) {
            throw new NameAlreadyExistsException("Ez a kategória név már foglalt: " + request.getName());
        }
        Categorie saved=categorieProcedureRepository.createCategorie(request.getName());

        return toResponseDto(saved);
    }

    public List<CategorieResponse> getAllCategories(){
        return categorieProcedureRepository.getAllCategorie().stream()
                .map(this::toResponseDto)
                .toList();
    }

    public CategorieResponse getCategoryById(Integer id){
        Categorie categorie=categorieProcedureRepository.getCategorieById(id)
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen kategória: "+id));
        return toResponseDto(categorie);
    }

    @Transactional
    public CategorieResponse updateCategory(Integer id, UpdateCategorieRequest request){
        Categorie categorie=categorieProcedureRepository.getCategorieById(id)
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen kategória: "+id));
        if (!categorie.getName().equals(request.getName())&& categorieProcedureRepository.existsByName(request.getName())) {
            throw new NameAlreadyExistsException("Ez a kategória név már foglalt: " + request.getName());
        }
        Categorie saved=categorieProcedureRepository.updateCategorie(
                id,
                request.getName())
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen kategória: "+id));
        return toResponseDto(saved);
    }

    @Transactional
    public void softDeleteCategory(Integer id){
        Categorie categorie=categorieProcedureRepository.getCategorieById(id)
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen kategória: "+id));
        categorieProcedureRepository.softDeleteCategory(id);
    }

}
