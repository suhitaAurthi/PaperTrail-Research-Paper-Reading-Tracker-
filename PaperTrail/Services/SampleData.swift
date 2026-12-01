//
//  SampleData.swift
//  PaperTrail
//
//  Offline backup. If there is no internet, the Discover tab can load these
//  five real papers instead.
//
//  The data is a JSON STRING in exactly the same format as a Crossref
//  response, and it is decoded with the SAME function the API uses
//  (PaperAPIService.decodePapers). So JSON parsing can be shown even
//  without internet.
//

import Foundation

enum SampleData {

    // A copy of what https://api.crossref.org/works would send back.
    // The abstracts keep their <jats:p> tags on purpose, so the same
    // tag-cleaning code runs on them.
    static let json = """
    {
      "status": "ok",
      "message": {
        "items": [
          {
            "DOI": "10.1109/CVPR.2016.90",
            "title": ["Deep Residual Learning for Image Recognition"],
            "author": [
              { "given": "Kaiming", "family": "He" },
              { "given": "Xiangyu", "family": "Zhang" },
              { "given": "Shaoqing", "family": "Ren" },
              { "given": "Jian", "family": "Sun" }
            ],
            "issued": { "date-parts": [[2016, 6]] },
            "container-title": ["2016 IEEE Conference on Computer Vision and Pattern Recognition (CVPR)"],
            "publisher": "IEEE",
            "abstract": "<jats:p>Introduces residual learning: layers learn a small change that is added to their input through shortcut connections. This makes networks with more than 100 layers easy to train, and a 152-layer ResNet won the ImageNet 2015 classification challenge.</jats:p>"
          },
          {
            "DOI": "10.1145/3065386",
            "title": ["ImageNet Classification with Deep Convolutional Neural Networks"],
            "author": [
              { "given": "Alex", "family": "Krizhevsky" },
              { "given": "Ilya", "family": "Sutskever" },
              { "given": "Geoffrey E.", "family": "Hinton" }
            ],
            "issued": { "date-parts": [[2017, 5, 24]] },
            "container-title": ["Communications of the ACM"],
            "publisher": "Association for Computing Machinery (ACM)",
            "abstract": "<jats:p>Trains a large convolutional neural network on 1.2 million ImageNet images using GPUs, ReLU activations and dropout. It cut the top-5 error rate far below earlier methods and started the deep learning wave in computer vision.</jats:p>"
          },
          {
            "DOI": "10.18653/v1/N19-1423",
            "title": ["BERT: Pre-training of Deep Bidirectional Transformers for Language Understanding"],
            "author": [
              { "given": "Jacob", "family": "Devlin" },
              { "given": "Ming-Wei", "family": "Chang" },
              { "given": "Kenton", "family": "Lee" },
              { "given": "Kristina", "family": "Toutanova" }
            ],
            "issued": { "date-parts": [[2019]] },
            "container-title": ["Proceedings of the 2019 Conference of the North American Chapter of the Association for Computational Linguistics: Human Language Technologies"],
            "publisher": "Association for Computational Linguistics",
            "abstract": "<jats:p>Pre-trains a deep bidirectional Transformer on unlabeled text by predicting hidden (masked) words and whether two sentences follow each other. Adding just one output layer and fine-tuning gives state-of-the-art results on many language tasks.</jats:p>"
          },
          {
            "DOI": "10.48550/arXiv.1706.03762",
            "title": ["Attention Is All You Need"],
            "author": [
              { "given": "Ashish", "family": "Vaswani" },
              { "given": "Noam", "family": "Shazeer" },
              { "given": "Niki", "family": "Parmar" },
              { "given": "Jakob", "family": "Uszkoreit" },
              { "given": "Llion", "family": "Jones" },
              { "given": "Aidan N.", "family": "Gomez" },
              { "given": "Lukasz", "family": "Kaiser" },
              { "given": "Illia", "family": "Polosukhin" }
            ],
            "issued": { "date-parts": [[2017, 6, 12]] },
            "publisher": "arXiv",
            "abstract": "<jats:p>Proposes the Transformer, a sequence model built only on attention, with no recurrence or convolutions. It trains much faster in parallel and set new best scores on English-German and English-French translation.</jats:p>"
          },
          {
            "DOI": "10.48550/arXiv.1301.3781",
            "title": ["Efficient Estimation of Word Representations in Vector Space"],
            "author": [
              { "given": "Tomas", "family": "Mikolov" },
              { "given": "Kai", "family": "Chen" },
              { "given": "Greg", "family": "Corrado" },
              { "given": "Jeffrey", "family": "Dean" }
            ],
            "issued": { "date-parts": [[2013, 1, 16]] },
            "publisher": "arXiv",
            "abstract": "<jats:p>Presents two simple models, CBOW and Skip-gram, that learn word vectors from very large text collections in a few hours. The vectors capture meaning, so similar words end up close to each other.</jats:p>"
          }
        ]
      }
    }
    """

    // Decodes the JSON above with the API's own decoder.
    // If decoding ever failed we return an empty list instead of crashing.
    static func papers() -> [Paper] {
        let data = Data(json.utf8)
        do {
            return try PaperAPIService.decodePapers(from: data)
        } catch {
            print("Sample data could not be decoded: \(error)")
            return []
        }
    }
}
