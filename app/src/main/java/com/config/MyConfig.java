package com.config;
import org.springframework.context.annotation.*;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.authentication.builders.AuthenticationManagerBuilder;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
@Configuration @EnableWebSecurity
public class MyConfig extends WebSecurityConfigurerAdapter {
 private final UserDetailsServiceImpl userDetails; private final PasswordEncoder encoder;
 private final PasswordUpgradeService upgrade; private final AuthenticationSuccessHandler success;
 public MyConfig(UserDetailsServiceImpl userDetails,PasswordEncoder encoder,PasswordUpgradeService upgrade,AuthenticationSuccessHandler success){
  this.userDetails=userDetails;this.encoder=encoder;this.upgrade=upgrade;this.success=success;
 }
 @Bean public DaoAuthenticationProvider authenticationProvider(){
  DaoAuthenticationProvider p=new DaoAuthenticationProvider();p.setUserDetailsService(userDetails);p.setPasswordEncoder(encoder);p.setUserDetailsPasswordService(upgrade);return p;
 }
 @Override protected void configure(AuthenticationManagerBuilder auth){auth.authenticationProvider(authenticationProvider());}
 @Override protected void configure(HttpSecurity http)throws Exception{
  http.authorizeRequests()
   .antMatchers("/css/**","/js/**","/image/**","/","/about","/signin","/register","/createuser","/actuator/health").permitAll()
   .antMatchers("/admin","/admin/**").hasRole("ADMIN")
   .antMatchers("/user","/user/**","/candidate/**","/addcandidate").hasRole("NORMAL")
   .anyRequest().authenticated()
   .and().formLogin().loginPage("/signin").loginProcessingUrl("/dologin").successHandler(success).failureUrl("/signin?error=true").permitAll()
   .and().logout().logoutUrl("/logout").logoutSuccessUrl("/?logout=true").invalidateHttpSession(true).deleteCookies("JSESSIONID").permitAll()
   .and().headers().frameOptions().deny();
 }
}
