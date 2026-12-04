package com.config;
import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;
import com.service.UserService;
@Service
public class PasswordUpgradeService implements UserDetailsPasswordService {
 private final UserService users;
 public PasswordUpgradeService(UserService users){this.users=users;}
 public UserDetails updatePassword(UserDetails user,String newPassword){
  users.upgradePassword(user.getUsername(),newPassword);
  return new org.springframework.security.core.userdetails.User(user.getUsername(),newPassword,user.getAuthorities());
 }
}
