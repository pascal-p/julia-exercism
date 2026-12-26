# canonical data version 1.0.0

using Test
include("pythagorean-triplet.jl")

@testset "triplets whose sum is 12" begin
    @test pythagorean_triplets(12) == [(3, 4, 5)]
end

@testset "triplets whose sum is 108" begin
    @test pythagorean_triplets(108) == [(27, 36, 45)]
end

@testset "triplets whose sum is 1000" begin
    @test pythagorean_triplets(1000) == [(200, 375, 425)]
end

@testset "triplets whose sum is 1001" begin
    @test pythagorean_triplets(1001) == []
end

@testset "returns all matching triplets" begin
    @test pythagorean_triplets(90) == [(9, 40, 41), (15, 36, 39)]
end

@testset "several matching triplets" begin
    @test pythagorean_triplets(840) == [
        (40, 399, 401),
        (56, 390, 394),
        (105, 360, 375),
        (120, 350, 370),
        (140, 336, 364),
        (168, 315, 357),
        (210, 280, 350),
        (240, 252, 348),
    ]
end

@testset "triplets for large number" begin

    @test pythagorean_triplets(30_000) == [
        (1200, 14375, 14425),
        (1875, 14000, 14125),
        (5000, 12000, 13000),
        (6000, 11250, 12750),
        (7500, 10000, 12500),
    ]

    @test pythagorean_triplets(50_000) == [(10000, 18750, 21250),]

    @test pythagorean_triplets(100_000) == [(20000, 37500, 42500), (21875, 36000, 42125)]

    @test pythagorean_triplets(100_256) == [(13728, 42175, 44353), (18798, 38560, 42898)]

    @test pythagorean_triplets(1_000_000_256) == [(281_250_072, 304_347_904, 414_402_280)]
end

@testset "edge cases and integer types" begin
    @test pythagorean_triplets(0) == Tuple{Int,Int,Int}[]
    @test pythagorean_triplets(-12) == Tuple{Int,Int,Int}[]
    @test pythagorean_triplets(11) == Tuple{Int,Int,Int}[]
    @test pythagorean_triplets(13) == Tuple{Int,Int,Int}[]
    @test pythagorean_triplets(1001) isa Vector{Tuple{Int,Int,Int}}
    @test pythagorean_triplets(12) isa Vector{Tuple{Int,Int,Int}}

    @test pythagorean_triplets(Int8(120)) == [
        (Int8(20), Int8(48), Int8(52)),
        (Int8(24), Int8(45), Int8(51)),
        (Int8(30), Int8(40), Int8(50)),
    ]
    @test pythagorean_triplets(Int8(120)) isa Vector{Tuple{Int8,Int8,Int8}}
    @test pythagorean_triplets(Int32(1000)) == [(Int32(200), Int32(375), Int32(425))]
    @test pythagorean_triplets(Int32(1000)) isa Vector{Tuple{Int32,Int32,Int32}}
    @test pythagorean_triplets(UInt(90)) ==
          [(UInt(9), UInt(40), UInt(41)), (UInt(15), UInt(36), UInt(39))]
    @test pythagorean_triplets(BigInt(1000)) == [(BigInt(200), BigInt(375), BigInt(425))]
    @test pythagorean_triplets(true) == Tuple{Bool,Bool,Bool}[]
end

@testset "Triplet helpers and ptriplets" begin
    t = Triplet(3, 4, 5)
    @test to_tuple(t) == (3, 4, 5)
    @test string(t) == "(3, 4, 5)"

    @test ptriplets(0) == (Triplet{Int}[], 0, 0)
    @test ptriplets(-10) == (Triplet{Int}[], 0, 0)
    @test ptriplets(4) == (Triplet{Int}[], 0, 0)
    @test ptriplets(5)[1] == [Triplet(3, 4, 5)]

    @test ptriplets(840)[2] == 131   # number of primitive triples with c ≤ 840
    @test ptriplets(1000)[2] == 158  # number of primitive triples with c ≤ 1000

    # Strict lexicographic sort by (x, y, z)
    @test sort!(to_tuple.(ptriplets(1000)[1])) == sort([
        (3, 4, 5),
        (5, 12, 13),
        (7, 24, 25),
        (8, 15, 17),
        (9, 40, 41),
        (11, 60, 61),
        (12, 35, 37),
        (13, 84, 85),
        (15, 112, 113),
        (16, 63, 65),
        (17, 144, 145),
        (19, 180, 181),
        (20, 21, 29),
        (20, 99, 101),
        (21, 220, 221),
        (23, 264, 265),
        (24, 143, 145),
        (25, 312, 313),
        (27, 364, 365),
        (28, 45, 53),
        (28, 195, 197),
        (29, 420, 421),
        (31, 480, 481),
        (32, 255, 257),
        (33, 544, 545),
        (33, 56, 65),
        (35, 612, 613),
        (36, 77, 85),
        (36, 323, 325),
        (37, 684, 685),
        (39, 760, 761),
        (39, 80, 89),
        (40, 399, 401),
        (41, 840, 841),
        (43, 924, 925),
        (44, 117, 125),
        (44, 483, 485),
        (48, 55, 73),
        (48, 575, 577),
        (51, 140, 149),
        (52, 165, 173),
        (52, 675, 677),
        (56, 783, 785),
        (57, 176, 185),
        (60, 91, 109),
        (60, 221, 229),
        (60, 899, 901),
        (65, 72, 97),
        (68, 285, 293),
        (69, 260, 269),
        (75, 308, 317),
        (76, 357, 365),
        (84, 187, 205),
        (84, 437, 445),
        (85, 132, 157),
        (87, 416, 425),
        (88, 105, 137),
        (92, 525, 533),
        (93, 476, 485),
        (95, 168, 193),
        (96, 247, 265),
        (100, 621, 629),
        (104, 153, 185),
        (105, 608, 617),
        (105, 208, 233),
        (108, 725, 733),
        (111, 680, 689),
        (115, 252, 277),
        (116, 837, 845),
        (119, 120, 169),
        (120, 209, 241),
        (120, 391, 409),
        (123, 836, 845),
        (124, 957, 965),
        (129, 920, 929),
        (132, 475, 493),
        (133, 156, 205),
        (135, 352, 377),
        (136, 273, 305),
        (140, 171, 221),
        (145, 408, 433),
        (152, 345, 377),
        (155, 468, 493),
        (156, 667, 685),
        (160, 231, 281),
        (161, 240, 289),
        (165, 532, 557),
        (168, 425, 457),
        (168, 775, 793),
        (175, 288, 337),
        (180, 299, 349),
        (184, 513, 545),
        (185, 672, 697),
        (189, 340, 389),
        (195, 748, 773),
        (200, 609, 641),
        (203, 396, 445),
        (204, 253, 325),
        (205, 828, 853),
        (207, 224, 305),
        (215, 912, 937),
        (216, 713, 745),
        (217, 456, 505),
        (220, 459, 509),
        (225, 272, 353),
        (228, 325, 397),
        (231, 520, 569),
        (232, 825, 857),
        (240, 551, 601),
        (248, 945, 977),
        (252, 275, 373),
        (259, 660, 709),
        (260, 651, 701),
        (261, 380, 461),
        (273, 736, 785),
        (276, 493, 565),
        (279, 440, 521),
        (280, 351, 449),
        (280, 759, 809),
        (287, 816, 865),
        (297, 304, 425),
        (300, 589, 661),
        (301, 900, 949),
        (308, 435, 533),
        (315, 572, 653),
        (319, 360, 481),
        (333, 644, 725),
        (336, 377, 505),
        (336, 527, 625),
        (341, 420, 541),
        (348, 805, 877),
        (364, 627, 725),
        (368, 465, 593),
        (369, 800, 881),
        (372, 925, 997),
        (385, 552, 673),
        (387, 884, 965),
        (396, 403, 565),
        (400, 561, 689),
        (407, 624, 745),
        (420, 851, 949),
        (429, 700, 821),
        (429, 460, 629),
        (432, 665, 793),
        (451, 780, 901),
        (455, 528, 697),
        (464, 777, 905),
        (468, 595, 757),
        (473, 864, 985),
        (481, 600, 769),
        (504, 703, 865),
        (533, 756, 925),
        (540, 629, 829),
        (555, 572, 797),
        (580, 741, 941),
        (615, 728, 953),
        (616, 663, 905),
        (696, 697, 985),
    ])
end
