package com.config;
import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;
import com.repository.UserRepository;
@Service
public class UserDetailsServiceImpl implements UserDetailsService {
 private final UserRepository users;
 public UserDetailsServiceImpl(UserRepository users){this.users=users;}
 public UserDetails loadUserByUsername(String username){
  return users.findByEmailIgnoreCase(username.trim()).map(CustomUserDetails::new)
   .orElseThrow(()->new UsernameNotFoundException("Invalid email or password"));
 }
}
