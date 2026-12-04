package com.model;
import javax.persistence.*;
import lombok.*;
@Entity
@Table(name="candidate")
@Data @NoArgsConstructor @AllArgsConstructor
public class Candidate {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Integer id;
 @Column(nullable=false,unique=true,length=100) private String candidate;
 @Column(nullable=false) private int votes=0;
}
