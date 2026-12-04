package com.repository;
import java.util.Optional;
import javax.persistence.LockModeType;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import com.model.User;
public interface UserRepository extends JpaRepository<User,Integer> {
 Optional<User> findByEmailIgnoreCase(String email);
 @Lock(LockModeType.PESSIMISTIC_WRITE)
 @Query("select u from User u where lower(u.email)=lower(:email)")
 Optional<User> findByEmailForUpdate(@Param("email") String email);
}
