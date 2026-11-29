package hu.targykor.vizsgaremek.service;

import hu.targykor.vizsgaremek.dto.request.CreateUserRequest;
import hu.targykor.vizsgaremek.dto.request.UpdateUserRequest;
import hu.targykor.vizsgaremek.dto.response.UserResponse;
import hu.targykor.vizsgaremek.exception.EmailAlreadyExistsException;
import hu.targykor.vizsgaremek.exception.ResourceNotFoundException;
import hu.targykor.vizsgaremek.exception.UsernameAlreadyExistsException;
import hu.targykor.vizsgaremek.model.User;
import hu.targykor.vizsgaremek.repository.UserProcedureRepository;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserProcedureRepository userProcedureRepository;
    private final PasswordEncoder passwordEncoder;

    @Transactional
    public UserResponse createUser(CreateUserRequest request) {
        if(userProcedureRepository.existsByUsername(request.getUsername())) {
            throw new UsernameAlreadyExistsException("Ez a felhasználónév már foglalt: " + request.getUsername());
        }
        if (userProcedureRepository.existsByEmail(request.getEmail())) {
            throw new EmailAlreadyExistsException("Ez az email már foglalt: " + request.getEmail());
        }
        User saved= userProcedureRepository.createUser(
                request.getUsername(),
                request.getFirstName(),
                request.getLastName(),
                request.getEmail(),
                request.getPhoneNumber(),
                passwordEncoder.encode(request.getPassword()));

        return toResponseDto(saved);
    }

    public List<UserResponse> getAllUser(){
        return userProcedureRepository.getAllUser().stream()
                .map(this::toResponseDto)
                .toList();
    }

    private UserResponse toResponseDto(User user){
        return UserResponse.builder()
                .id(user.getId())
                .username(user.getUsername())
                .firstName(user.getFirstName())
                .lastName(user.getLastName())
                .avatarUrl(user.getAvatarUrl())
                .email(user.getEmail())
                .phoneNumber(user.getPhoneNumber())
                .role(user.getRole())
                .emailVerifiedAt(user.getEmailVerifiedAt())
                .lastLogin(user.getLastLogin())
                .createdAt(user.getCreatedAt())
                .updatedAt(user.getUpdatedAt())
                .build();
    }

    public UserResponse getUserById(Integer id){
        User user= userProcedureRepository.getUserById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Nincs ilyen felhasználó: " + id));
        return toResponseDto(user);
    }

    @Transactional
    public UserResponse updateUser(Integer id, UpdateUserRequest request){
        User user= userProcedureRepository.getUserById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Nincs ilyen felhasználó: " + id));

        if (!user.getUsername().equals(request.getUsername())&& userProcedureRepository.existsByUsername(request.getUsername())){
            throw new UsernameAlreadyExistsException("Ez az felhasználónéb már foglalt: " + request.getUsername());
        }

        if (!user.getEmail().equals(request.getEmail())&& userProcedureRepository.existsByEmail(request.getEmail())){
            throw new EmailAlreadyExistsException("Ez az email már foglalt: " + request.getEmail());
        }

        User saved= userProcedureRepository.updateUser(
                id,
                request.getUsername(),
                request.getFirstName(),
                request.getLastName(),
                request.getAvatarUrl(),
                request.getEmail(),
                request.getPhoneNumber())
                .orElseThrow(() -> new ResourceNotFoundException("Nincs ilyen felhasználó: " + id));
        return toResponseDto(saved);

    }

    @Transactional
    public void softDeleteUser(Integer id){
        User user= userProcedureRepository.getUserById(id)
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen felhasználó: "+id));
        userProcedureRepository.softDeleteUser(id);
    }
}
