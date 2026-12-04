package com.config;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
/** Accepts legacy plaintext hashes once, then upgrades them to BCrypt after successful login. */
@Component
public class LegacyAwarePasswordEncoder implements PasswordEncoder {
 private final BCryptPasswordEncoder bcrypt=new BCryptPasswordEncoder(12);
 public String encode(CharSequence raw){return bcrypt.encode(raw);}
 public boolean matches(CharSequence raw,String stored){
  if(stored==null) return false;
  if(stored.startsWith("$2a$")||stored.startsWith("$2b$")||stored.startsWith("$2y$")) return bcrypt.matches(raw,stored);
  return raw.toString().equals(stored);
 }
 public boolean upgradeEncoding(String stored){return stored==null || !(stored.startsWith("$2a$")||stored.startsWith("$2b$")||stored.startsWith("$2y$"));}
}
