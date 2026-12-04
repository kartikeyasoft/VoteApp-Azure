package com.service;
import java.util.Locale;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.model.User;
import com.repository.UserRepository;
@Service
public class UserService {
 private final UserRepository users;
 private final PasswordEncoder encoder;
 public UserService(UserRepository users, PasswordEncoder encoder){this.users=users;this.encoder=encoder;}
 public boolean existsByEmail(String email){return users.findByEmailIgnoreCase(email.trim()).isPresent();}
 @Transactional
 public User register(String name,String email,String rawPassword,String phone){
  String normalized=email.trim().toLowerCase(Locale.ROOT);
  if(users.findByEmailIgnoreCase(normalized).isPresent()) throw new IllegalArgumentException("An account with this email already exists.");
  User u=new User(); u.setName(name.trim()); u.setEmail(normalized); u.setPassword(encoder.encode(rawPassword));
  u.setPhone(phone.trim()); u.setRole("ROLE_NORMAL"); u.setStatus(null);
  return users.save(u);
 }
 public User getByEmail(String email){return users.findByEmailIgnoreCase(email).orElseThrow(()->new IllegalArgumentException("User not found"));}
 @Transactional
 public void upgradePassword(String email,String encoded){User u=getByEmail(email);u.setPassword(encoded);users.save(u);}
}
