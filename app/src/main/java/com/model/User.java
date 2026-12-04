package com.model;
import javax.persistence.*;
import lombok.*;
@Entity
@Table(name = "user")
@Data
@NoArgsConstructor
@AllArgsConstructor
@ToString(exclude = "password")
public class User {
 @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Integer id;
 @Column(nullable=false, unique=true, length=190) private String email;
 @Column(nullable=false, length=100) private String name;
 @Column(nullable=false, length=100) private String password;
 @Column(length=15) private String phone;
 @Column(length=20) private String status;
 @Column(nullable=false, length=30) private String role = "ROLE_NORMAL";
}
