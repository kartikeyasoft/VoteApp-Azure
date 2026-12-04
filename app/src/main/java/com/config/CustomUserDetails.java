package com.config;
import java.util.Collections;
import java.util.Collection;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import com.model.User;
public class CustomUserDetails implements UserDetails {
 private final User user;
 public CustomUserDetails(User user){this.user=user;}
 public Collection<? extends GrantedAuthority> getAuthorities(){return Collections.singletonList(new SimpleGrantedAuthority(user.getRole()));}
 public String getPassword(){return user.getPassword();}
 public String getUsername(){return user.getEmail();}
 public boolean isAccountNonExpired(){return true;}
 public boolean isAccountNonLocked(){return true;}
 public boolean isCredentialsNonExpired(){return true;}
 public boolean isEnabled(){return true;}
}
